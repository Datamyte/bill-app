class BillItem < ApplicationRecord
  field :quantity, type: Integer
  field :unit_price, type: Float
  field :tax_percentage, type: Float, default: 0
  field :item_subtotal, type: Float, default: 0
  field :item_tax, type: Float, default: 0
  field :item_total, type: Float, default: 0

  belongs_to :bill
  belongs_to :product

  validates :quantity, presence: true, numericality: { greater_than: 0 }
  validates :unit_price, presence: true, numericality: { greater_than_or_equal_to: 0 }

  before_save :calculate_item_totals

  private

  def calculate_item_totals
    self.item_subtotal = unit_price * quantity
    self.item_tax = item_subtotal * (tax_percentage / 100)
    self.item_total = item_subtotal + item_tax
  end
end
