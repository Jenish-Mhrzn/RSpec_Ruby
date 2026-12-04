require_relative "shopping_cart"

RSpec.describe ShoppingCart do

    it "should give the customer name" do
        cart=ShoppingCart.new("Jenish")
        expect(cart.customer_name).to eq("Jenish")
        expect([]).to be_empty
    end

    it "should add items" do
        cart=ShoppingCart.new("Jenish")
        cart.add_item("Laptop", 50000, 1)
        expect(cart.items).to eq([{name:"Laptop", price: 50000, quantity:1}])
    end

    it "should display correct price" do
        cart=ShoppingCart.new("jenish")
        cart.add_item("Charger", 2000, 1)
        cart.add_item("Laptop", 50000, 1)
        expect(cart.total_price).to eq(52000)
    end

    it "display total items in cart" do
        cart=ShoppingCart.new("Jenish")
        cart.add_item("Charger", 2000, 1)
        cart.add_item("Laptop", 50000, 1)
        expect(cart.total_items).to eq(2)
    end

    it "remove the removed items from the cart" do
        cart=ShoppingCart.new("Jenish")
        cart.add_item("Charger", 10000,3)
        cart.add_item("Laptop", 50000, 1)
        cart.add_item("Phone", 80000, 1)
        cart.remove_item("Charger")
        expect(cart.items).to eq([
            {name:"Charger", price:10000, quantity:2},
            {name:"Laptop", price:50000, quantity:1}, 
            {name:"Phone", price:80000, quantity:1}
        ])
    end
end