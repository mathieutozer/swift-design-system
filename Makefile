.PHONY: test css example

test: ## Run the package test suite
	swift test

css: ## Generate web CSS custom-property files for all built-in themes
	swift run DesignSystemCSSExport themes/css

example: ## Generate the example app workspace via Tuist (then open Example/DesignSystemExample.xcworkspace)
	cd Example && tuist install && tuist generate --no-open
