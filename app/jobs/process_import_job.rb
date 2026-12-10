class ProcessImportJob < ApplicationJob
  queue_as :imports

  retry_on StandardError, wait: 10.seconds, attempts: 3 do |job, error|
    import = Import.find(job.arguments.first)
    import.update!(
      status: :failed,
      completed_at: Time.current,
      error_message: error.message
    )
  end

  def perform(import_id)
    import = Import.find(import_id)
    
    # prevent a completed import from being processed again
    return if import.completed? || import.completed_with_errors? 
    
    import.with_lock do
      return if import.processing? # prevent multiple jobs from processing the same import
      import.update!(
        status: :processing,
        started_at: Time.current,
        completed_at: nil,
        total_records: 0,
        successful_records: 0,
        duplicate_records: 0,
        failed_records: 0,
        error_message: nil
      )

      import.import_errors.delete_all # clear any previous errors

      EmployeeCsvProcessor.call(import)

      import.update!(
        status: import.import_errors.exists? ? :completed_with_errors : :completed,
        completed_at: Time.current
      )
    end

  end
end
