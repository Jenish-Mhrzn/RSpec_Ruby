class ShoppingCart
  attr_reader :customer_name, :items

  def initialize(customer_name)
    @customer_name = customer_name
    @items = []
  end

  def add_item(name, price, quantity)
    @items << {
      name: name,
      price: price,
      quantity: quantity
    }
  end

  def total_price
    @items.sum do |item|
      item[:price] * item[:quantity]
    end
  end

  def total_items
    @items.sum do |item|
        item[:quantity]
    end
  end

  def remove_item(name)
  item = @items.find { |item| item[:name] == name }

  return unless item

  if item[:quantity] > 1
    item[:quantity] -= 1
  else
    @items.delete(item)
  end
end
end