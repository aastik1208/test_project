class Import < ApplicationRecord
    has_one_attached :file

    has_many :import_errors, dependent: :destroy

    enum :status, { pending: 0, processing: 1, completed: 2, completed_with_errors: 3, failed: 4 }
end
