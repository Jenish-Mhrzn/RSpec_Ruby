require_relative "bank_account"

RSpec.describe BankAccount do

    it "initialize the owner and balance" do
        acc=BankAccount.new("jenish", 10000)
        expect(acc.owner).to eq("jenish")
        expect(acc.check_balance).to eq(10000)
    end

    it "add the amount to the balance" do
        acc=BankAccount.new("jenish", 10000)
        acc.deposit(10000)
        expect(acc.check_balance).to eq(20000)
    end

    it "withdraw amount from the balance" do
        acc=BankAccount.new("jenish", 10000)
        acc.withdraw(10000)
        expect(acc.check_balance).to eq(0)
    end

    it "should display insufficient balance" do
        acc=BankAccount.new("Jenish", 10000)
        result=acc.withdraw(15000)
        expect(result).to eq("Insufficient balance")
        expect(acc.balance).to eq(10000)
    end

    it "display the total balance" do
        acc=BankAccount.new("jenish", 10000)
        expect(acc.check_balance).to eq(10000)
    end
end