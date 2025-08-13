package mango

import (
	"io"
	"net/http"
)

func ManGoHandler() func(w http.ResponseWriter, r *http.Request) {
	return devNullHandler()
}

// DevNullHandler returns an http.Handler that writes all request bodies to /dev/null.
func devNullHandler() func(w http.ResponseWriter, r *http.Request) {
	return func(w http.ResponseWriter, r *http.Request) {
		defer r.Body.Close()
		io.Copy(io.Discard, r.Body)
	}
}
