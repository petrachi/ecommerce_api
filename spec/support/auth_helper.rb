module AuthHelper
  def auth_token_for(user)
    JsonWebToken.encode(user_id: user.id)
  end

  def auth_header_for(user)
    "Bearer #{auth_token_for(user)}"
  end
end

RSpec.configure do |config|
  config.include AuthHelper
end
