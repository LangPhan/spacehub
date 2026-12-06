module StripeConfig
  module_function

  def configured?
    ENV["STRIPE_SECRET_KEY"].present?
  end

  def webhook_secret
    ENV.fetch("STRIPE_WEBHOOK_SECRET", nil)
  end
end

Stripe.api_key = ENV.fetch("STRIPE_SECRET_KEY", nil) if StripeConfig.configured?
