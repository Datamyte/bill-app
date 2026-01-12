class Denomination
  include Mongoid::Document
  include Mongoid::Timestamps

  field :value, type: Float
  field :count, type: Integer, default: 0

  validates :value, presence: true, uniqueness: true
  validates :value, numericality: { greater_than: 0 }
  validates :count, numericality: { greater_than_or_equal_to: 0, only_integer: true }

  def self.by_value_desc
    all.sort_by { |d| d.value.to_f }.reverse
  end
end
