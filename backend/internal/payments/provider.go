package payments

import (
	"context"
	"net/http"
)

// PaymentIntent is returned when creating a new payment; for COD it is empty.
type PaymentIntent struct {
	ProviderRef string // gateway transaction ID or empty
	RedirectURL string // checkout URL for online payments, empty for COD
}

type PaymentEvent struct {
	ProviderRef string
	Status      string // "paid" | "failed" | "refunded"
	AmountCents int64
}

type Order struct {
	ID          string
	TotalCents  int64
	Currency    string
	Description string
	CustomerPhone string
}

// Provider is the payment gateway abstraction.
// Add a new gateway by implementing this interface and registering it.
type Provider interface {
	Name() string
	CreatePayment(ctx context.Context, order Order) (PaymentIntent, error)
	HandleWebhook(ctx context.Context, r *http.Request) (PaymentEvent, error)
	Refund(ctx context.Context, paymentID string, amountCents int64) error
}

var registry = map[string]Provider{}

func Register(p Provider) {
	registry[p.Name()] = p
}

func Get(name string) (Provider, bool) {
	p, ok := registry[name]
	return p, ok
}
