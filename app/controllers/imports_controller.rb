class ImportsController < ApplicationController
  def new
    @import = Import.new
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

  private
  def import_params
    params.require(:import).permit(:file)
  end
end
