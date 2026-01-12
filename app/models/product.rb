class Product < ApplicationRecord
  field :name, type: String
  field :product_id, type: String
  field :available_stocks, type: Integer, default: 0
  field :price, type: Float
  field :tax_percentage, type: Float, default: 0

  validates :name, :product_id, :price, presence: true
  validates :product_id, uniqueness: true
  validates :price, :tax_percentage, :available_stocks, numericality: { greater_than_or_equal_to: 0 }

  has_many :bill_items, dependent: :destroy

  # Provide bills via bill_items (Mongoid doesn't support `has_many :through`)
  def bills
    bill_items.map(&:bill)
  end
end
