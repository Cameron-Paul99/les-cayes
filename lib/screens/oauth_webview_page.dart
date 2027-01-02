import 'package:material_ui/material_ui.dart';
import 'package:webview_flutter/webview_flutter.dart';

import 'package:les_cayes/auth/auth_exception.dart';
import 'package:les_cayes/auth/oauth_callback.dart';

/// In-app browser that finishes Google or Apple login against jacmel.
class OAuthWebViewPage extends StatefulWidget {
  const OAuthWebViewPage({
    super.key,
    required this.provider,
    required this.authorizationUrl,
  });

  final String provider;
  final Uri authorizationUrl;

  @override
  State<OAuthWebViewPage> createState() => _OAuthWebViewPageState();
}

class _OAuthWebViewPageState extends State<OAuthWebViewPage> {
  late final WebViewController _controller;
  var _loading = true;
  String? _error;

  String get _title {
    switch (widget.provider) {
      case 'apple':
        return 'Sign in with Apple';
      case 'google':
        return 'Sign in with Google';
      default:
        return 'Sign in';
    }
  }

  @override
  void initState() {
    super.initState();
    final redirectUri = OAuthCallback.redirectUri(widget.authorizationUrl);
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (_) {
            if (mounted) {
              setState(() => _loading = true);
            }
          },
          onPageFinished: (url) => _handlePageFinished(url, redirectUri),
          onWebResourceError: (error) {
            if (!mounted) {
              return;
            }
            setState(() {
              _loading = false;
              _error = error.description;
            });
          },
        ),
      )
      ..loadRequest(widget.authorizationUrl);
  }

  Future<void> _handlePageFinished(String url, String? redirectUri) async {
    if (!mounted) {
      return;
    }

    setState(() => _loading = false);

    if (redirectUri == null ||
        !OAuthCallback.matchesRedirect(url, redirectUri)) {
      return;
    }

    try {
      final raw = await _controller.runJavaScriptReturningResult(
        'document.body ? (document.body.innerText || document.body.textContent || "") : ""',
      );
      final identity = OAuthCallback.parseIdentity(
        OAuthCallback.unwrapJavaScriptResult(raw),
      );
      if (!mounted) {
        return;
      }
      Navigator.of(context).pop(identity);
    } on AuthException catch (error) {
      if (!mounted) {
        return;
      }
      setState(() => _error = error.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_title)),
      body: Column(
        children: [
          if (_loading) const LinearProgressIndicator(),
          if (_error != null)
            MaterialBanner(
              content: Text(_error!),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Close'),
                ),
              ],
            ),
          Expanded(child: WebViewWidget(controller: _controller)),
        ],
      ),
    );
  }
}
