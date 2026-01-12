class Bill < ApplicationRecord
  field :customer_email, type: String
  field :subtotal, type: Float, default: 0.0
  field :total_tax, type: Float, default: 0.0
  field :total_amount, type: Float, default: 0.0
  field :paid_amount, type: Float, default: 0.0
  field :balance, type: Float, default: 0.0
  field :status, type: String, default: "completed"
  field :created_at, type: DateTime, default: -> { Time.current }

  validates :customer_email, presence: true
  validates :customer_email, format: { with: URI::MailTo::EMAIL_REGEXP, message: "must be a valid email" }

  has_many :bill_items, dependent: :destroy
  has_many :bill_denominations, dependent: :destroy

  def calculate_totals
    self.subtotal = bill_items.sum { |item| item.item_subtotal.to_f }.round(2)
    self.total_tax = bill_items.sum { |item| item.item_tax.to_f }.round(2)
    self.total_amount = bill_items.sum { |item| item.item_total.to_f }.round(2)
    self.balance = (paid_amount.to_f - total_amount.to_f).round(2)
    save
  end

  def generate_balance_denominations
    bill_denominations.destroy_all
    return if balance <= 0.0

    remaining = (balance.to_f).round(2)
    denominations = Denomination.by_value_desc

    denominations.each do |denom|
      break if remaining <= 0.0
      denom_value = denom.value.to_f
      next if denom_value <= 0.0 || denom.count.to_i <= 0

      # how many of this denom are needed and available
      needed = (remaining / denom_value).to_i
      take = [needed, denom.count.to_i].min
      if take > 0
        bill_denominations.create!(denomination_value: denom_value, count: take)
        # decrement shop inventory
        denom.set(count: denom.count.to_i - take)
        remaining = (remaining - (take * denom_value)).round(2)
      end
    end

    # If remaining > 0 here, exact change could not be made with current inventory.
    # leave remaining as small remainder (no further action).
  end

  def send_invoice_email
    BillMailer.invoice_email(self).deliver_now
  end
end
