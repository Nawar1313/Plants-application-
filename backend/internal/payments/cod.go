package payments

import (
	"context"
	"net/http"
)

// CODProvider marks orders as paid when the admin confirms delivery.
// No redirect URL is generated; payment_status is updated via the admin panel.
type CODProvider struct{}

func init() { Register(&CODProvider{}) }

func (c *CODProvider) Name() string { return "cod" }

func (c *CODProvider) CreatePayment(_ context.Context, _ Order) (PaymentIntent, error) {
	return PaymentIntent{}, nil // nothing to do; payment happens at doorstep
}

func (c *CODProvider) HandleWebhook(_ context.Context, _ *http.Request) (PaymentEvent, error) {
	return PaymentEvent{}, nil // COD has no webhook
}

func (c *CODProvider) Refund(_ context.Context, _ string, _ int64) error {
	return nil // manual process
}
