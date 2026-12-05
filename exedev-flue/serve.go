// Package flue serves the exe.dev Flue install prompt from the exed binary.
// An AI coding agent fetches it when adding exe.dev to a Flue project:
//
//	curl -fsSL https://exe.dev/flue/exedev.md | claude
//
// The prompt points the agent at Flue's own exe.dev sandbox blueprint.
package flue

import (
	_ "embed"
	"net/http"
)

//go:embed exedev.md
var installDoc []byte

// Handle serves /flue/exedev.md. Returns true if the request was handled.
func Handle(w http.ResponseWriter, r *http.Request) bool {
	if r.Method != http.MethodGet && r.Method != http.MethodHead {
		return false
	}
	if r.URL.Path != "/flue/exedev.md" {
		return false
	}
	w.Header().Set("Content-Type", "text/markdown; charset=utf-8")
	w.Header().Set("Cache-Control", "public, max-age=300")
	w.Write(installDoc)
	return true
}
