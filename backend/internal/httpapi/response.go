package httpapi

import (
	"encoding/json"
	"net/http"
)

func writeJSON(w http.ResponseWriter, status int, v any) {
	w.Header().Set("Content-Type", "application/json")
	w.WriteHeader(status)
	_ = json.NewEncoder(w).Encode(v)
}

func apiError(code, message, messageAr string) map[string]string {
	return map[string]string{
		"code":       code,
		"message":    message,
		"message_ar": messageAr,
	}
}
