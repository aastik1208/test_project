class Employee < ApplicationRecord

    EMPLOYEE_TYPES = %w[full-time subcon].freeze

    validates :name,
              :email,
              :employee_type,
              :tech_stack,
              :experience,
              :location,
              :vendor_name, presence: true
    
    validates :email, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP }

    validates :employee_type, inclusion: { in: EMPLOYEE_TYPES }

    validates :experience, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
end
