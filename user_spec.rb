require_relative "user"

RSpec.describe User do
    it "should return user name and age" do
        user=User.new("Jenish", 22)
        expect(user.name).to eq("Jenish")
        expect(user.age).to eq(22)
    end
end