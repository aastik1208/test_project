require 'csv'

class CsvImportValidator
  MAX_FILE_SIZE = 10.megabytes
  ALLOWED_CONTENT_TYPES = [
    "text/csv",
    "application/csv"
  ].freeze

  REQUIRED_HEADERS = [
    "Name",
    "Email",
    "Employee Type",
    "Tech Stack",
    "Experience",
    "Location",
    "Vendor Name"
  ].freeze

  def initialize(file)
    @file = file
    @errors = []
  end


  def valid?
    validate_presence
    return @errors if @errors.any?

    validate_file_size
    validate_file_type
    validate_csv_headers
    validate_encoding
    @errors
  end

  private

  def validate_presence
    @errors << "Please select a CSV file" if @file.blank?
  end

  def validate_file_size
    if @file.size > MAX_FILE_SIZE
      @errors << "File size must be less than 10 MB"
    end
  end

  def validate_file_type
    extension = File.extname(@file.original_filename).downcase
    @errors << "Only CSV files are allowed" unless extension == ".csv"
    @errors << "Invalid file type" unless ALLOWED_CONTENT_TYPES.include?(@file.content_type)
  end

  def validate_csv_headers
    headers = nil
    CSV.foreach(@file.path, headers: true) do |row|
      headers ||= row.headers.map { |header| header.to_s.strip.downcase }
      break
    end
    if headers.blank?
      @errors << "CSV file must have headers"
      return
    end
    missing_headers = REQUIRED_HEADERS.reject { |header| headers.include?(header.downcase) }
    @errors << "Missing required headers: #{missing_headers.join(', ')}" if missing_headers.any?

  rescue CSV::MalformedCSVError
    @errors << "Malformed CSV file"
  end

  def validate_encoding
    File.foreach(@file.path, encoding: 'bom|utf-8') do |line|
      # read the file line by line to check for encoding issues
    end
  rescue ArgumentError, EncodingError
    @errors << "File encoding must be UTF-8"
  end

end
