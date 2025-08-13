package main

import (
	"context"
	"fmt"
	"net/http"

	"github.com/muzammilar/mangodb/internal/mango"
	"github.com/muzammilar/mangodb/internal/sighandler"
	"github.com/rs/zerolog"
)

func main() {
	// Parse command-line arguments
	//configPath := flag.String("config", "config/config.yaml", "Path to the configuration file")
	//flag.Parse()

	// Load configuration
	//cfg, err := config.LoadConfig(*configPath)
	//if err != nil {
	//	fmt.Printf("Error loading configuration: %v\n", err)
	//	return
	//}

	// Initialize logger
	logger := zerolog.New(zerolog.NewConsoleWriter()).With().Timestamp().Logger()
	//if cfg.Debug {
	//	logger = logger.Level(zerolog.DebugLevel)
	//} else {
	logger = logger.Level(zerolog.InfoLevel)
	//}

	logger.Info().Msg("Starting ManGoDB Web Server")

	// Create a context that can be cancelled
	ctx, cancel := context.WithCancel(context.Background())

	// Create a simple HTTP server
	mux := http.NewServeMux()
	mux.HandleFunc("/", mango.ManGoHandler())

	server := &http.Server{
		Addr:    fmt.Sprintf(":%d", 8080),
		Handler: mux,
	}

	// Start the HTTP server in a goroutine
	go func() {
		if err := server.ListenAndServe(); err != nil && err != http.ErrServerClosed {
			logger.Fatal().Err(err).Msg("Error Starting Server")
		}
	}()

	//SignalHandler (blocking operation)
	sighandler.SignalHandler(cancel, &logger)

	// Shut Down the web server
	if err := server.Shutdown(ctx); err != nil {
		logger.Fatal().Err(err).Msg("Error Shutting Down Server")
	}

	// Wait for all services to cleanly shutdown
	//wg.Wait()
}
