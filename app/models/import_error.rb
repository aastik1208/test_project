class ImportError < ApplicationRecord
  ERROR_TYPES = %w[validation_error duplicate_error].freeze

  belongs_to :import

  validates :row_number, presence: true
  validates :error_messages, presence: true
  validates :error_type, inclusion: { in: ERROR_TYPES }
end
