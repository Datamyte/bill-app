class BillMailer < ApplicationMailer
  default from: "billing@myapp.local"

  def invoice_email(bill)
    @bill = bill
    @bill_items = bill.bill_items
    mail(to: bill.customer_email, subject: "Your Invoice ##{bill.id}")
  end
end
