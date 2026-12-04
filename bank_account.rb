class BankAccount
    attr_reader :owner, :balance
    def initialize(owner, balance)
        @owner=owner
        @balance=balance
    end

    def deposit(amount)
        @balance +=amount
    end

    def withdraw(amount)
        if amount <= @balance
            @balance -=amount
        else
            "Insufficient balance"
        end
    end

    def check_balance
        @balance
    end
end

