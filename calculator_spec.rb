require_relative "calculator"

RSpec.describe Calculator do
    it "add two numbers" do
        calculation=Calculator.new
        expect(calculation.add(2,3)).to eq(5)
    end

    it "subtract two number" do
        calculation=Calculator.new
        expect(calculation.subtract(3,2)).to eq(1)
    end
end