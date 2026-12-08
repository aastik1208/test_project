class ImportError < ApplicationRecord
  belongs_to :import

  validates :row_number, presence: true
  validates :error_messages, presence: true
end
