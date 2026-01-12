class BillsController < ApplicationController
  def index
    @bills = Bill.all.order(created_at: :desc)
  end

  def new
    @bill = Bill.new
    @products = Product.all
    @denominations = Denomination.by_value_desc
  end

  def create
    @bill = Bill.new(bill_params)

    if @bill.save
      create_bill_items

      # Update shop denominations from form
      if params[:denominations].present?
        params[:denominations].each do |denom_id, cnt|
          denom = Denomination.where(id: denom_id).first
          next unless denom
          denom.count = cnt.to_i
          denom.save
        end
      end

      @bill.calculate_totals
      @bill.generate_balance_denominations

      # Send invoice asynchronously (non-blocking)
      begin
        BillMailer.invoice_email(@bill).deliver_later
      rescue StandardError => e
        Rails.logger.error("Email enqueue failed: #{e.message}")
      end

      redirect_to @bill, notice: "Bill created successfully"
    else
      @products = Product.all
      @denominations = Denomination.by_value_desc
      render :new
    end
  end

  def show
    @bill = Bill.find(params[:id])
  end

  def search_customer
    @customer_email = params[:email]
    @bills = Bill.where(customer_email: @customer_email).order(created_at: :desc) if @customer_email.present?
  end

  def customer_bill_details
    @bill = Bill.find(params[:id])
  end

  private

  def bill_params
    params.require(:bill).permit(:customer_email, :paid_amount)
  end

  def create_bill_items
    bill_items_params = params[:bill][:bill_items] || {}

    bill_items_params.each do |index, item_params|
      next if item_params[:product_id].blank? || item_params[:quantity].blank?

      product = Product.find(item_params[:product_id])
      @bill.bill_items.create(
        product_id: product.id,
        quantity: item_params[:quantity].to_i,
        unit_price: product.price,
        tax_percentage: product.tax_percentage
      )
    end
  end
end
