import 'dart:io';
import 'dart:typed_data';

import 'package:codeit/controller/mentor_message_controller.dart';
import 'package:codeit/controller/storage_controller.dart';
import 'package:codeit/model/mentor_message_model.dart';
import 'package:codeit/utils/app_color.dart';
import 'package:codeit/utils/dio_connection.dart';
import 'package:codeit/utils/helper.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_overlay_loader/flutter_overlay_loader.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:printing/printing.dart';
import 'package:url_launcher/url_launcher.dart';

class AskMentorView extends StatefulWidget {
  const AskMentorView({super.key, this.initialClassGroupId});

  final int? initialClassGroupId;

  @override
  State<AskMentorView> createState() => _AskMentorViewState();
}

class _AskMentorViewState extends State<AskMentorView> {
  late final MentorMessageController _controller;
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final ImagePicker _picker = ImagePicker();
  File? _selectedAttachment;
  Worker? _messagesWorker;
  int _lastMessageCount = 0;

  @override
  void initState() {
    super.initState();
    _controller = Get.put(MentorMessageController());
    if (widget.initialClassGroupId != null) {
      _controller.selectedGroupId.value = widget.initialClassGroupId;
      _controller.fetchMessages();
    }
    _messagesWorker = ever<List<MentorMessageItem>>(_controller.messages, (list) {
      if (mounted && list.length > _lastMessageCount) {
        _scrollToBottom();
      }
      _lastMessageCount = list.length;
    });
  }

  @override
  void dispose() {
    _messagesWorker?.dispose();
    _textController.dispose();
    _scrollController.dispose();
    Get.delete<MentorMessageController>();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _pickAttachment() async {
    final picked = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (picked != null && mounted) {
      setState(() {
        _selectedAttachment = File(picked.path);
      });
    }
  }

  Future<void> _handleSend() async {
    final text = _textController.text;
    final att = _selectedAttachment;
    final ok = await _controller.sendMessage(text: text, attachment: att);
    if (ok && mounted) {
      _textController.clear();
      setState(() {
        _selectedAttachment = null;
      });
      _scrollToBottom();
    }
  }

  Future<void> _openAttachment(String url) async {
    if (url.contains('/api/mentor-messages/attachment/')) {
      Loader.show(context);
      try {
        final token = StorageController().getToken();
        final res = await DioConnection.dio.get<List<int>>(
          url,
          options: Options(
            headers: {'Authorization': 'Bearer $token'},
            responseType: ResponseType.bytes,
          ),
        );
        Loader.hide();
        final bytes = Uint8List.fromList(res.data ?? []);
        if (bytes.isEmpty) {
          CustomDialogs.quickError(message: 'Attachment is empty.');
          return;
        }
        final isPdf = bytes.length >= 4 &&
            String.fromCharCodes(bytes.take(4)) == '%PDF';
        if (isPdf) {
          await Printing.layoutPdf(
            onLayout: (_) async => bytes,
            name: 'mentor_attachment.pdf',
          );
        } else if (mounted) {
          await showDialog<void>(
            context: context,
            builder: (ctx) => Dialog(
              backgroundColor: Colors.black,
              insetPadding: const EdgeInsets.all(16),
              child: Stack(
                children: [
                  InteractiveViewer(
                    child: Image.memory(bytes, fit: BoxFit.contain),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: IconButton(
                      onPressed: () => Navigator.of(ctx).pop(),
                      icon: const Icon(Icons.close, color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
          );
        }
      } catch (e) {
        Loader.hide();
        CustomDialogs.quickError(message: 'Could not open attachment.');
      }
      return;
    }

    final uri = Uri.tryParse(url);
    if (uri != null && await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.backgroundColor,
      appBar: AppBar(
        title: const Text(
          'Ask Your Mentor',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
        ),
        backgroundColor: Colors.white,
        foregroundColor: AppColor.darkNavy,
        elevation: 0,
        actions: [
          Obx(() => Padding(
                padding: const EdgeInsets.only(right: 14),
                child: Center(
                  child: _MentorStatusBadge(
                    status: _controller.mentorStatus.value,
                  ),
                ),
              )),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: AppColor.borderColor, height: 1),
        ),
      ),
      body: Obx(() {
        if (_controller.isLoading.value && _controller.classGroups.isEmpty) {
          return const Center(
            child: CircularProgressIndicator(color: AppColor.primaryOrange),
          );
        }

        if (_controller.classGroups.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColor.borderColor),
                ),
                child: const Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.forum_outlined,
                      size: 42,
                      color: AppColor.subtitleColor,
                    ),
                    SizedBox(height: 12),
                    Text(
                      'No Active Batches Found',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppColor.darkNavy,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'Once your course enrollment is approved, you can message your batch mentor directly here.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColor.subtitleColor,
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        final selectedGroup = _controller.selectedGroup;
        final messages = _controller.messages;

        return Column(
          children: [
            // Batch Selector & Mentor Info
            Container(
              color: Colors.white,
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    height: 54,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _controller.classGroups.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        final g = _controller.classGroups[index];
                        final isSelected = selectedGroup?.id == g.id;
                        return _BatchChip(
                          group: g,
                          isSelected: isSelected,
                          onTap: () => _controller.selectGroup(g.id),
                        );
                      },
                    ),
                  ),
                  if (selectedGroup != null) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(
                          Icons.school_rounded,
                          size: 14,
                          color: AppColor.primaryOrange,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            '${selectedGroup.courseName ?? selectedGroup.name} · Mentor: ${selectedGroup.mentorName ?? 'Not Assigned Yet'}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColor.subtitleColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            Container(height: 1, color: AppColor.borderColor),
            if (_controller.errorMessage.value != null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                color: const Color(0xFFFEF2F2),
                child: Row(
                  children: [
                    const Icon(
                      Icons.error_outline_rounded,
                      size: 16,
                      color: AppColor.errorRed,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _controller.errorMessage.value!,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColor.errorRed,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () => _controller.fetchMessages(),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),

            // Messages Thread
            Expanded(
              child: RefreshIndicator(
                color: AppColor.primaryOrange,
                onRefresh: _controller.fetchMessages,
                child: messages.isEmpty
                    ? ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: [
                          SizedBox(
                            height: MediaQuery.of(context).size.height * 0.45,
                            child: Center(
                              child: Padding(
                                padding: const EdgeInsets.all(24),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      width: 52,
                                      height: 52,
                                      decoration: BoxDecoration(
                                        color: AppColor.primaryOrangeLight,
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      child: const Icon(
                                        Icons.chat_bubble_outline_rounded,
                                        color: AppColor.primaryOrange,
                                        size: 24,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    const Text(
                                      'No messages yet',
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                        color: AppColor.darkNavy,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    const Text(
                                      'Send your question or problem below — your mentor will see it directly in the Mentor Portal.',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        color: AppColor.subtitleColor,
                                        height: 1.4,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      )
                    : ListView.builder(
                        controller: _scrollController,
                        padding: const EdgeInsets.all(14),
                        itemCount: messages.length,
                        itemBuilder: (context, index) {
                          final msg = messages[index];
                          return _MessageBubble(
                            msg: msg,
                            onOpenAttachment: _openAttachment,
                          );
                        },
                      ),
              ),
            ),

            // Composer
            SafeArea(
              top: false,
              child: Container(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(
                    top: BorderSide(color: AppColor.borderColor),
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (_selectedAttachment != null)
                      Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColor.primaryOrangeLight,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.image_rounded,
                              size: 15,
                              color: AppColor.primaryOrange,
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                _selectedAttachment!.path.split('/').last,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppColor.darkNavy,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            GestureDetector(
                              onTap: () =>
                                  setState(() => _selectedAttachment = null),
                              child: const Icon(
                                Icons.close_rounded,
                                size: 16,
                                color: AppColor.primaryOrange,
                              ),
                            ),
                          ],
                        ),
                      ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        IconButton(
                          onPressed: _pickAttachment,
                          tooltip: 'Attach image',
                          icon: const Icon(
                            Icons.attach_file_rounded,
                            color: AppColor.subtitleColor,
                          ),
                        ),
                        Expanded(
                          child: TextField(
                            controller: _textController,
                            minLines: 1,
                            maxLines: 4,
                            maxLength: 2000,
                            textInputAction: TextInputAction.newline,
                            decoration: InputDecoration(
                              counterText: '',
                              hintText:
                                  'Ask ${selectedGroup?.mentorName ?? 'your mentor'}...',
                              hintStyle: const TextStyle(
                                fontSize: 13.5,
                                color: AppColor.subtitleColor,
                              ),
                              filled: true,
                              fillColor: AppColor.backgroundColor,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 10,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: const BorderSide(
                                  color: AppColor.borderColor,
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: const BorderSide(
                                  color: AppColor.borderColor,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: const BorderSide(
                                  color: AppColor.primaryOrange,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        SizedBox(
                          height: 44,
                          width: 44,
                          child: ElevatedButton(
                            onPressed:
                                _controller.isSending.value ? null : _handleSend,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColor.primaryOrange,
                              foregroundColor: Colors.white,
                              padding: EdgeInsets.zero,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: _controller.isSending.value
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Icon(Icons.send_rounded, size: 19),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      }),
    );
  }
}

class _MentorStatusBadge extends StatelessWidget {
  const _MentorStatusBadge({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final isOnline = status == 'online';
    final isDnd = status == 'dnd';
    final bg = isOnline
        ? const Color(0xFFECFDF5)
        : isDnd
            ? const Color(0xFFFFF1F2)
            : const Color(0xFFF1F5F9);
    final border = isOnline
        ? const Color(0xFFA7F3D0)
        : isDnd
            ? const Color(0xFFFECDD3)
            : const Color(0xFFE2E8F0);
    final fg = isOnline
        ? const Color(0xFF065F46)
        : isDnd
            ? const Color(0xFFBE123C)
            : const Color(0xFF475569);
    final label = isOnline
        ? 'Online'
        : isDnd
            ? 'Do Not Disturb'
            : 'Offline';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isOnline
                  ? const Color(0xFF10B981)
                  : isDnd
                      ? const Color(0xFFE11D48)
                      : const Color(0xFF94A3B8),
            ),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}

class _BatchChip extends StatelessWidget {
  const _BatchChip({
    required this.group,
    required this.isSelected,
    required this.onTap,
  });

  final MentorBatchGroup group;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final dotColor = group.mentorStatus == 'online'
        ? const Color(0xFF10B981)
        : group.mentorStatus == 'dnd'
            ? const Color(0xFFE11D48)
            : const Color(0xFF94A3B8);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColor.primaryOrangeLight
              : AppColor.backgroundColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? AppColor.primaryOrange : AppColor.borderColor,
            width: isSelected ? 1.4 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: dotColor,
              ),
            ),
            const SizedBox(width: 7),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  group.name,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color:
                        isSelected ? AppColor.primaryOrange : AppColor.darkNavy,
                  ),
                ),
                Text(
                  group.mentorName ?? group.courseName ?? 'Mentor',
                  style: const TextStyle(
                    fontSize: 10.5,
                    color: AppColor.subtitleColor,
                  ),
                ),
              ],
            ),
            if (group.unreadCount > 0) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColor.primaryOrange,
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  '${group.unreadCount}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({
    required this.msg,
    required this.onOpenAttachment,
  });

  final MentorMessageItem msg;
  final void Function(String url) onOpenAttachment;

  @override
  Widget build(BuildContext context) {
    final isStudent = msg.isStudent;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment:
            isStudent ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 3, left: 4, right: 4),
            child: Text(
              '${msg.senderName} · ${msg.time}',
              style: const TextStyle(
                fontSize: 11,
                color: AppColor.subtitleColor,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.of(context).size.width * 0.78,
            ),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: isStudent ? AppColor.primaryOrange : Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(16),
                  topRight: const Radius.circular(16),
                  bottomLeft: Radius.circular(isStudent ? 16 : 4),
                  bottomRight: Radius.circular(isStudent ? 4 : 16),
                ),
                border: isStudent
                    ? null
                    : Border.all(color: AppColor.borderColor),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (msg.message.isNotEmpty)
                    Text(
                      msg.message,
                      style: TextStyle(
                        fontSize: 13.5,
                        height: 1.4,
                        color: isStudent ? Colors.white : AppColor.darkNavy,
                      ),
                    ),
                  if (msg.attachmentUrl != null &&
                      msg.attachmentUrl!.isNotEmpty) ...[
                    if (msg.message.isNotEmpty) const SizedBox(height: 8),
                    InkWell(
                      onTap: () => onOpenAttachment(msg.attachmentUrl!),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.attach_file_rounded,
                            size: 15,
                            color: isStudent
                                ? Colors.white
                                : AppColor.primaryOrange,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'View Attachment',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              decoration: TextDecoration.underline,
                              color: isStudent
                                  ? Colors.white
                                  : AppColor.primaryOrange,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
