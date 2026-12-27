class_name Web
## What is different when the game runs inside a browser page. The page itself is tools/web/shell.html, and tools/web.sh builds it.
static func here() -> bool: return OS.has_feature("web")
static func ready() -> void:           # the first picture is up: the page takes its cover away
	if here(): JavaScriptBridge.eval("window.hubrisReady && window.hubrisReady()", true)
static func outside() -> bool: return not here() or not JavaScriptBridge.eval("'claude' in window", true)   # a claude.ai page may talk to nobody but claude.ai
static func ask(name: String) -> String: var v = JavaScriptBridge.eval("new URLSearchParams(location.search).get('%s')||''" % name, true) if here() else ""; return str(v)   # ?name=value behind the address
