class BillDenomination
  include Mongoid::Document
  include Mongoid::Timestamps

  field :denomination_value, type: Float
  field :count, type: Integer, default: 0

  belongs_to :bill

  validates :denomination_value, numericality: { greater_than: 0 }
  validates :count, numericality: { greater_than_or_equal_to: 0, only_integer: true }
end
