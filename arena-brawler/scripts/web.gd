class_name Web
## What is different when the game runs inside a browser page. The page itself is tools/web/shell.html, and tools/web.sh builds it.
static func here() -> bool: return OS.has_feature("web")
static func ready() -> void:           # the first picture is up: the page takes its cover away
	if here(): JavaScriptBridge.eval("window.hubrisReady && window.hubrisReady()", true)
