import 'package:material_ui/material_ui.dart';

import '../../mock/mock_app_store.dart';
import '../../mock/models/app_models.dart';
import '../state/app_store_scope.dart';
import '../theme/app_colors.dart';
import '../utils/formatters.dart';
import 'mock_artwork.dart';

/// شاشة محادثة مشتركة متزامنة بين العميل والحلاق مع رد آلي محاكى بعد ثانية.
class SharedChatView extends StatefulWidget {
  const SharedChatView({
    super.key,
    required this.viewerRole,
    required this.peerName,
    required this.peerSubtitle,
    required this.peerPalette,
    required this.quickReplies,
  });

  final UserRole viewerRole;
  final String peerName;
  final String peerSubtitle;
  final int peerPalette;
  final List<String> quickReplies;

  @override
  State<SharedChatView> createState() => _SharedChatViewState();
}

class _SharedChatViewState extends State<SharedChatView> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _send([String? preset]) {
    final String text = (preset ?? _controller.text).trim();
    if (text.isEmpty) return;
    AppStoreScope.read(context).sendChatMessage(
      senderRole: widget.viewerRole,
      text: text,
    );
    _controller.clear();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent + 80,
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final MockAppStore store = AppStoreScope.of(context);
    final List<ChatMessage> messages = store.chatMessages;
    final ThemeData theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Row(
          children: <Widget>[
            MockAvatar(
              name: widget.peerName,
              paletteIndex: widget.peerPalette,
              radius: 19,
              isOnline: true,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    widget.peerName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall,
                  ),
                  Text(
                    widget.peerSubtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.success,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: <Widget>[
          IconButton(
            tooltip: 'اتصال محاكى',
            icon: const Icon(Icons.call_outlined),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('جارٍ محاكاة الاتصال بـ ${widget.peerName}...'),
                ),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: <Widget>[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            color: AppColors.gold.withValues(alpha: 0.12),
            child: Row(
              children: <Widget>[
                const Icon(
                  Icons.confirmation_number_outlined,
                  size: 16,
                  color: AppColors.gold,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'محادثة مرتبطة بالحجز #BG-2041 • الرد الآلي يعمل بعد ثانية واحدة',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(14),
              itemCount: messages.length,
              itemBuilder: (BuildContext context, int index) {
                final ChatMessage msg = messages[index];
                final bool isMine = msg.senderRole == widget.viewerRole;
                return Align(
                  alignment: isMine
                      ? AlignmentDirectional.centerStart
                      : AlignmentDirectional.centerEnd,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    constraints: BoxConstraints(
                      maxWidth: MediaQuery.sizeOf(context).width * 0.78,
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: isMine
                          ? (isDark ? AppColors.gold : AppColors.charcoal)
                          : theme.colorScheme.surface,
                      borderRadius: BorderRadiusDirectional.only(
                        topStart: const Radius.circular(16),
                        topEnd: const Radius.circular(16),
                        bottomStart: Radius.circular(isMine ? 4 : 16),
                        bottomEnd: Radius.circular(isMine ? 16 : 4),
                      ),
                      border: isMine
                          ? null
                          : Border.all(color: theme.colorScheme.outline),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          msg.text,
                          style: TextStyle(
                            fontSize: 13.5,
                            color: isMine
                                ? (isDark ? AppColors.charcoal : Colors.white)
                                : theme.colorScheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          AppFormatters.time12(msg.sentAt),
                          style: TextStyle(
                            fontSize: 10,
                            color: isMine
                                ? (isDark ? Colors.black54 : Colors.white70)
                                : theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          SizedBox(
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: widget.quickReplies.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (_, int i) => ActionChip(
                label: Text(
                  widget.quickReplies[i],
                  style: const TextStyle(fontSize: 12),
                ),
                onPressed: () => _send(widget.quickReplies[i]),
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _send(),
                      decoration: const InputDecoration(
                        hintText: 'اكتب رسالتك هنا...',
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: _send,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(48, 48),
                      padding: EdgeInsets.zero,
                    ),
                    child: const Icon(Icons.send_rounded, size: 20),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
