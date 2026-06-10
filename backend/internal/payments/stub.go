package payments

import (
	"context"
	"net/http"
)

// StubProvider simulates an online payment gateway for development and testing.
// In dev mode the checkout URL points to a simple backend page that auto-confirms.
type StubProvider struct {
	BaseURL string
}

func (s *StubProvider) Name() string { return "stub" }

func (s *StubProvider) CreatePayment(_ context.Context, order Order) (PaymentIntent, error) {
	return PaymentIntent{
		ProviderRef: "stub_" + order.ID,
		RedirectURL: s.BaseURL + "/stub-checkout?order=" + order.ID,
	}, nil
}

func (s *StubProvider) HandleWebhook(_ context.Context, r *http.Request) (PaymentEvent, error) {
	orderID := r.URL.Query().Get("order")
	return PaymentEvent{
		ProviderRef: "stub_" + orderID,
		Status:      "paid",
	}, nil
}

func (s *StubProvider) Refund(_ context.Context, _ string, _ int64) error {
	return nil
}
