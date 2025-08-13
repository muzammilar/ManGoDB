//go:build test_all || test_unit

package mango

import (
	"net/http"
	"net/http/httptest"
	"testing"
)

func BenchmarkInserts(b *testing.B) {
	benchmarkManGoHandler(b)
}

func BenchmarkUpdates(b *testing.B) {
	benchmarkManGoHandler(b)
}

func BenchmarkDeletes(b *testing.B) {
	benchmarkManGoHandler(b)
}

func benchmarkManGoHandler(b *testing.B) {
	// Create a test HTTP server
	ts := httptest.NewServer(http.HandlerFunc(ManGoHandler()))
	defer ts.Close()

	// Create a new HTTP request
	req, _ := http.NewRequest(http.MethodPost, ts.URL, nil)

	// Run the benchmark loop
	for b.Loop() {
		// Perform the HTTP request
		resp, err := http.DefaultClient.Do(req)
		if err != nil {
			b.Fatal(err)
		}
		resp.Body.Close() // Close the response body to avoid resource leaks
	}
}
