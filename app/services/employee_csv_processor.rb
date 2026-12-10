require 'csv'
require 'set'

class EmployeeCsvProcessor
    BATCH_SIZE = 1000

    def self.call(import)
        new(import).call
    end

    def initialize(import)
        @import = import
        @seen_emails = Set.new 
        @current_row_number = 0
    end

    def call
        @import.file.open do |file|
            batch = []
            CSV.foreach(file.path, headers: true) do |row|
                @current_row_number += 1
                batch << {row: row, csv_row_number: @current_row_number}
                if batch.size >= BATCH_SIZE
                    process_batch(batch)
                    batch.clear
                end
            end
            process_batch(batch) unless batch.empty? 
        end
    end

    private

    def process_batch(batch)
        valid_records = []
        errors = []
        duplicate_count = 0
        batch.each do |item|
            row = item[:row]
            csv_row_number = item[:csv_row_number]
            attributes = employee_attributes(row)
            email = attributes[:email]

            @import.increment!(:total_records)

            # detect duplicates email in csv file
            if email.present? && @seen_emails.include?(email)
                duplicate_count += 1
                next
            end

            employee =  Employee.new(attributes)

            if employee.valid?
                valid_records << attributes

                @seen_emails.add(email) if email.present?
            else
                errors << {
                    import_id: @import.id,
                    row_number: csv_row_number,
                    email: email,
                    employee_data: row.to_h,
                    error_messages: employee.errors.full_messages,
                    created_at: Time.current,
                    updated_at: Time.current
                }
            end
        end

        save_errors_and_duplicates(errors, duplicate_count, valid_records)

        insert_valid_records(valid_records) if valid_records.any?

    end

    def save_errors_and_duplicates(errors, duplicate_count, valid_records)  

        if errors.any?
            ImportError.insert_all(errors)
            @import.increment!(:failed_records, errors.size)
        end

        if duplicate_count > 0
            @import.increment!(:duplicate_records, duplicate_count)
        end

    end

    def insert_valid_records(valid_records)
        return if valid_records.empty?

        result = Employee.insert_all(
            valid_records,
            unique_by: :index_employees_on_email # Ensure this index exists in your database
        )

        @import.increment!(:successful_records, result.count)
        duplicates = valid_records.length - result.count
        @import.increment!(:duplicate_records, duplicates) if duplicates.positive?
    end

    def employee_attributes(row)
        values = row.to_h.each_with_object({}) do |(header, value), normalized|
            normalized[header.to_s.strip.downcase] = value
        end

        {
            name: values["name"]&.strip,
            email: values["email"]&.strip&.downcase,
            employee_type: values["employee type"]&.strip,
            tech_stack: values["tech stack"]&.strip,
            experience: values["experience"]&.strip,
            location: values["location"]&.strip,
            vendor_name: values["vendor name"]&.strip
        }
    end
end