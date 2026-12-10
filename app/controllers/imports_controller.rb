class ImportsController < ApplicationController
  def new
    @import = Import.new
  end

  def index
    @imports = Import.order(created_at: :desc).page(params[:page]).per(10)
  end

  def create
    # Rails.logger.info "Received file upload request: #{params[:import][:file].inspect}"
    uploaded_file = import_params[:file]
    validation_errors = CsvImportValidator.new(uploaded_file).valid?
    # Rails.logger.info "Validation errors: #{validation_errors.inspect}"
    if validation_errors.any?
      @import = Import.new
      @errors = validation_errors

      return render :new, status: :unprocessable_entity
    end

    @import = Import.create(filename: uploaded_file.original_filename, status: :pending)
    @import.file.attach(uploaded_file)

    ProcessImportJob.perform_later(@import.id)

    redirect_to @import, notice: "File uploaded and queued for processing"
  end

  def show
    @import = Import.find(params[:id])
  end

  def download_errors
    @import = Import.find(params[:id])
    errors = @import.import_errors.order(:row_number)

    csv = CSV.generate(headers: true) do |csv|
      csv << ["Row Number", "Email", "Employee Data", "Error Messages", "Error Type"]

      errors.each do |error|
        csv << [
          error.row_number,
          safe_csv_value(error.email),
          safe_csv_value(error.employee_data.to_json),
          safe_csv_value(error.error_messages.join(", ")),
          error.error_type
        ]
      end

    end

    send_data csv, filename: "import_errors_#{@import.id}.csv"
  end

  private

  # prevent csv formula injection by prefixing any cell value that starts with =, +, -, or @ with a single quote
  def safe_csv_value(value)
    value = value.to_s

    if value.starts_with?("=", "+", "-", "@")
      "'#{value}"
    else
      value
    end
  end
  
  def import_params
    params.require(:import).permit(:file)
  end
end
