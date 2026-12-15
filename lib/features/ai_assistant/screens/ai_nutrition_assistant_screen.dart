import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/supabase/supabase_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/repositories/auth_repository.dart';
import '../../../shared/repositories/planner_and_assistant_repository.dart';
import '../data/ai_assistant_mock_data.dart';
import '../data/ai_assistant_models.dart';
import '../services/ai_voice_service.dart';
import '../widgets/ai_assistant_top_bar.dart';
import '../widgets/ai_bottom_nav_bar.dart';
import '../widgets/ai_chat_bubble.dart';
import '../widgets/ai_chat_composer.dart';
import '../widgets/ai_coach_header.dart';

/// Screen 20: SEHATI AI Nutrition Assistant interactive chat interface.
class AiNutritionAssistantScreen extends StatefulWidget {
  const AiNutritionAssistantScreen({
    super.key,
    this.unreadNotificationCount = 2,
    this.activeBottomTabIndex = 2,
    this.onNotificationsTap,
    this.onProfileTap,
    this.onAddMealToDiary,
    this.onBottomTabSelected,
  });

  final int unreadNotificationCount;
  final int activeBottomTabIndex;
  final VoidCallback? onNotificationsTap;
  final VoidCallback? onProfileTap;
  final ValueChanged<RecipeRecommendation>? onAddMealToDiary;
  final ValueChanged<int>? onBottomTabSelected;

  @override
  State<AiNutritionAssistantScreen> createState() =>
      _AiNutritionAssistantScreenState();
}

class _AiNutritionAssistantScreenState
    extends State<AiNutritionAssistantScreen> {
  final GlobalKey<FormState> _composerFormKey = GlobalKey<FormState>();
  final TextEditingController _inputController = TextEditingController();
  final FocusNode _inputFocusNode = FocusNode();
  final ScrollController _scrollController = ScrollController();
  final AiVoiceService _voiceService = AiVoiceService();

  late DailyBalanceContext _balance;
  late List<AiChatMessage> _messages;
  late bool _isInitialLoading;
  bool _isVoiceListening = false;
  bool _isTranscribing = false;
  bool _isCoachTyping = false;
  String? _speakingMessageId;
  Timer? _replyTimer;

  @override
  void initState() {
    super.initState();
    _balance = AiAssistantMockData.initialDailyBalance;
    _messages = AiAssistantMockData.initialMessages();
    _isInitialLoading =
        SupabaseService.isInitialized && AuthRepository.currentUser != null;
    _loadLiveCoachSession();
  }

  Future<void> _loadLiveCoachSession() async {
    if (!SupabaseService.isInitialized || AuthRepository.currentUser == null) {
      if (_isInitialLoading && mounted) {
        setState(() => _isInitialLoading = false);
      }
      return;
    }
    try {
      final session = await PlannerAndAssistantRepository.fetchCoachSession();
      if (!mounted) return;
      setState(() {
        _balance = session.balance;
        _messages = session.messages;
        _isInitialLoading = false;
      });
      _scrollToBottom();
    } catch (_) {
      if (mounted) setState(() => _isInitialLoading = false);
    }
  }

  @override
  void dispose() {
    _replyTimer?.cancel();
    _voiceService.dispose();
    _inputController.dispose();
    _inputFocusNode.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: AppConstants.mediumAnimation,
        curve: Curves.easeOutCubic,
      );
    });
  }

  Future<void> _handleSendMessage({bool fromVoice = false}) async {
    if (!(_composerFormKey.currentState?.validate() ?? false)) {
      return;
    }

    final String text = _inputController.text.trim();
    final String userMessageId =
        'user_${DateTime.now().microsecondsSinceEpoch}';
    final bool wasVoice = fromVoice || _isVoiceListening;
    final List<AiChatMessage> priorHistory = List<AiChatMessage>.of(_messages);
    final String lang = AppLocaleController.isArabic ? 'ar' : 'en';

    setState(() {
      _isVoiceListening = false;
      _isCoachTyping = true;
      _messages.add(
        AiChatMessage(
          id: userMessageId,
          sender: ChatSender.user,
          text: text,
          timestampLabel: context.tr('Just now', 'الآن'),
          isRead: false,
        ),
      );
      if (text.toLowerCase().contains('water') || text.contains('ماء')) {
        _balance = _balance.copyWith(
          waterLiters: (_balance.waterLiters + 0.25).clamp(0.0, 4.0),
        );
      }
      _inputController.clear();
    });
    _composerFormKey.currentState?.reset();

    _scrollToBottom();

    if (SupabaseService.isInitialized && AuthRepository.currentUser != null) {
      try {
        final AiChatMessage reply =
            await PlannerAndAssistantRepository.sendCoachMessage(
          messageText: text,
          balance: _balance,
          isVoice: wasVoice,
          history: priorHistory,
          language: lang,
        );
        if (!mounted) return;
        setState(() {
          final int sentIndex = _messages
              .indexWhere((AiChatMessage m) => m.id == userMessageId);
          if (sentIndex != -1) {
            _messages[sentIndex] = _messages[sentIndex].copyWith(isRead: true);
          }
          _messages.add(reply);
          _isCoachTyping = false;
        });
        _scrollToBottom();
        if (wasVoice) {
          unawaited(_speakCoachMessage(reply));
        }
      } catch (error) {
        if (!mounted) return;
        setState(() => _isCoachTyping = false);
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(content: Text(AuthRepository.friendlyErrorMessage(error))),
          );
      }
      return;
    }

    _replyTimer?.cancel();
    _replyTimer = Timer(const Duration(milliseconds: 650), () {
      if (!mounted) return;
      final AiChatMessage reply = AiAssistantMockData.buildCoachReply(
        userQuery: text,
        balance: _balance,
      );
      setState(() {
        final int sentIndex =
            _messages.indexWhere((AiChatMessage m) => m.id == userMessageId);
        if (sentIndex != -1) {
          _messages[sentIndex] = _messages[sentIndex].copyWith(isRead: true);
        }
        _messages.add(reply);
        _isCoachTyping = false;
      });
      _scrollToBottom();
    });
  }

  void _handlePromptChipTap(QuickPromptChip chip) {
    _inputController
      ..text = chip.label
      ..selection = TextSelection.fromPosition(
        TextPosition(offset: chip.label.length),
      );
    _inputFocusNode.requestFocus();
  }

  Future<void> _handleVoiceToggle() async {
    if (_isCoachTyping || _isTranscribing) return;

    if (!_isVoiceListening) {
      await _voiceService.stopSpeaking();
      final bool started = await _voiceService.startRecording();
      if (!mounted) return;
      if (!started) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(
                context.tr(
                  'Microphone permission is required for voice input.',
                  'يرجى السماح بإذن الميكروفون للتحدث صوتياً.',
                ),
              ),
              behavior: SnackBarBehavior.floating,
            ),
          );
        return;
      }
      setState(() {
        _speakingMessageId = null;
        _isVoiceListening = true;
      });
      return;
    }

    setState(() {
      _isVoiceListening = false;
      _isTranscribing = true;
    });

    String? transcript;
    try {
      final VoiceRecordingResult recording =
          await _voiceService.stopRecordingAndReadResult();
      if (!mounted) return;
      if (recording.bytes == null || recording.bytes!.isEmpty) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(
                context.tr(
                  'No voice audio captured. Please try again.',
                  'لم يتم التقاط صوت. حاول مرة أخرى.',
                ),
              ),
              behavior: SnackBarBehavior.floating,
            ),
          );
        return;
      }

      if (recording.isSilent) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(
                context.tr(
                  'Microphone captured silence. If using Android Emulator, enable "Virtual microphone uses host audio input" in Emulator (...) -> Microphone.',
                  'الميكروفون لم يلتقط أي صوت. إذا كنت تستخدم الإيميوليتر، فعّل خيار المايك من إعدادات الإيميوليتر (... ← Microphone).',
                ),
              ),
              behavior: SnackBarBehavior.floating,
              duration: const Duration(seconds: 5),
            ),
          );
        return;
      }

      final String lang = AppLocaleController.isArabic ? 'ar' : 'en';
      transcript = await PlannerAndAssistantRepository.transcribeVoiceAudio(
        recording.bytes!,
        mimeType: 'audio/wav',
        language: lang,
      );
    } finally {
      if (mounted) {
        setState(() => _isTranscribing = false);
      }
    }
    if (!mounted) return;

    if (transcript == null || transcript.trim().isEmpty) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              context.tr(
                'Could not transcribe voice clearly. Check internet or sign in and try again.',
                'تعذّر تحويل الصوت إلى نص. تأكد من الاتصال وحاول مجدداً.',
              ),
            ),
            behavior: SnackBarBehavior.floating,
          ),
        );
      return;
    }

    _inputController
      ..text = transcript
      ..selection = TextSelection.fromPosition(
        TextPosition(offset: transcript.length),
      );
    await _handleSendMessage(fromVoice: true);
  }

  Future<void> _speakCoachMessage(AiChatMessage message) async {
    if (_speakingMessageId == message.id) {
      await _voiceService.stopSpeaking();
      if (mounted) setState(() => _speakingMessageId = null);
      return;
    }

    if (mounted) setState(() => _speakingMessageId = message.id);
    await _voiceService.speak(
      text: message.text,
      fetchDeepgramTts: PlannerAndAssistantRepository.synthesizeCoachSpeech,
    );
  }

  Future<void> _handleAddRecipeToDiary(RecipeRecommendation recipe) async {
    if (recipe.isAddedToDiary) return;

    setState(() {
      _messages = _messages.map((AiChatMessage msg) {
        if (msg.recipeRecommendation?.id == recipe.id) {
          return msg.copyWith(
            recipeRecommendation:
                msg.recipeRecommendation!.copyWith(isAddedToDiary: true),
          );
        }
        return msg;
      }).toList();

      _balance = _balance.copyWith(
        consumedCalories: _balance.consumedCalories + recipe.calories,
        consumedProteinGrams:
            _balance.consumedProteinGrams + recipe.proteinGrams,
        deficitKcal: _balance.deficitKcal + recipe.calories,
      );
    });

    if (SupabaseService.isInitialized && AuthRepository.currentUser != null) {
      await PlannerAndAssistantRepository.logCoachRecipeToDiary(recipe);
    }

    if (!mounted) return;
    widget.onAddMealToDiary?.call(recipe.copyWith(isAddedToDiary: true));

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            '${recipe.title} added to Dinner Diary (+${recipe.calories} kcal)',
          ),
          backgroundColor: AppColors.primaryDark,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  void _showConversationHistorySheet() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (BuildContext sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenMargin,
              0,
              AppSpacing.screenMargin,
              AppSpacing.space24,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Text(
                      sheetContext.tr('Conversation History', 'سجل المحادثات'),
                      style: AppTextStyles.headlineMedium.copyWith(
                        color: Theme.of(sheetContext).colorScheme.onSurface,
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () {
                        Navigator.of(sheetContext).pop();
                        setState(() {
                          _balance = AiAssistantMockData.initialDailyBalance;
                          _messages = AiAssistantMockData.initialMessages();
                        });
                      },
                      icon: const Icon(Icons.refresh_rounded, size: 18),
                      label: Text(sheetContext.tr('Reset Demo', 'إعادة ضبط')),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.space12),
                ...AiAssistantMockData.conversationHistory.map(
                  (ConversationHistoryItem item) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.accentAIContainer,
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                      ),
                      child: const Icon(
                        Icons.forum_outlined,
                        color: AppColors.accentAI,
                        size: 20,
                      ),
                    ),
                    title: Text(
                      item.title,
                      style: AppTextStyles.titleSmall,
                    ),
                    subtitle: Text(
                      '${item.dateLabel} • ${item.preview}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bodySmall,
                    ),
                    trailing: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceVariant,
                        borderRadius: AppRadius.pillBorderRadius,
                      ),
                      child: Text(
                        item.modeBadge,
                        style: AppTextStyles.labelSmall.copyWith(
                          color: AppColors.accentAI,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    onTap: () => Navigator.of(sheetContext).pop(),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: <Widget>[
            AiAssistantTopBar(
              unreadNotificationCount: widget.unreadNotificationCount,
              onNotificationsTap: widget.onNotificationsTap,
              onProfileTap: widget.onProfileTap,
            ),
            AiCoachHeader(
              balance: _balance,
              onHistoryTap: _showConversationHistorySheet,
            ),
            Expanded(
              child: _isInitialLoading
                  ? const Center(child: CircularProgressIndicator())
                  : ListView.separated(
                controller: _scrollController,
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screenMargin,
                  AppSpacing.space8,
                  AppSpacing.screenMargin,
                  AppSpacing.space16,
                ),
                itemCount: _messages.length + (_isCoachTyping ? 1 : 0),
                separatorBuilder: (_, _) =>
                    const SizedBox(height: AppSpacing.space16),
                itemBuilder: (BuildContext context, int index) {
                  if (_isCoachTyping && index == _messages.length) {
                    return const _CoachTypingIndicator();
                  }
                  final AiChatMessage msg = _messages[index];
                  return AiChatBubble(
                    message: msg,
                    isSpeaking: _speakingMessageId == msg.id,
                    onSpeakPressed: msg.sender == ChatSender.coach
                        ? () => _speakCoachMessage(msg)
                        : null,
                    onAddRecipeToDiary: _handleAddRecipeToDiary,
                  );
                },
              ),
            ),
            AiChatComposer(
              formKey: _composerFormKey,
              controller: _inputController,
              focusNode: _inputFocusNode,
              promptChips: AiAssistantMockData.quickPromptChips,
              isVoiceListening: _isVoiceListening,
              isTranscribing: _isTranscribing,
              onSend: _handleSendMessage,
              onVoiceToggle: _handleVoiceToggle,
              onPromptChipTap: _handlePromptChipTap,
            ),
          ],
        ),
      ),
      bottomNavigationBar: AiBottomNavBar(
        activeIndex: widget.activeBottomTabIndex,
        onTabSelected: widget.onBottomTabSelected,
      ),
    );
  }
}

class _CoachTypingIndicator extends StatelessWidget {
  const _CoachTypingIndicator();

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Row(
      children: <Widget>[
        Container(
          width: 32,
          height: 32,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              colors: <Color>[AppColors.accentAI, AppColors.primary],
            ),
          ),
          child: const Icon(
            Icons.hub_rounded,
            color: AppColors.onPrimary,
            size: 17,
          ),
        ),
        const SizedBox(width: AppSpacing.space8),
        Flexible(
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.space16,
              vertical: AppSpacing.space12,
            ),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(color: colors.outline, width: 0.8),
            ),
            child: Text(
              context.tr(
                'SEHATI Coach is analyzing your metabolic balance...',
                'مساعد SEHATI الذكي يحلل توازنك الغذائي...',
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.accentAI,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
