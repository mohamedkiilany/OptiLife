import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:optilife_app/core/models/chat_message.dart';
import 'package:optilife_app/core/services/optilife_api_service.dart';
import 'chat_state.dart';

class ChatCubit extends Cubit<ChatState> {
  final OptiLifeApiService _apiService;
  CancelToken? _cancelToken;

  ChatCubit(this._apiService) : super(const ChatState());

  Future<void> sendMessage(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;

    _cancelToken?.cancel('Cancelled due to new message');
    _cancelToken = CancelToken();

    final updatedMessages = [
      ...state.messages,
      ChatMessage(text: trimmed, isUser: true),
    ];

    emit(
      state.copyWith(
        status: ChatStatus.loading,
        messages: updatedMessages,
        clearError: true,
      ),
    );

    try {
      final reply = await _apiService.sendChatMessage(
        trimmed,
        cancelToken: _cancelToken,
      );

      if (!isClosed) {
        emit(
          state.copyWith(
            status: ChatStatus.success,
            messages: [
              ...updatedMessages,
              ChatMessage(text: reply, isUser: false),
            ],
          ),
        );
      }
    } catch (e) {
      if (_cancelToken?.isCancelled ?? false) return;
      if (!isClosed) {
        emit(
          state.copyWith(
            status: ChatStatus.failure,
            errorMessage: e.toString().replaceFirst('Exception: ', ''),
          ),
        );
      }
    }
  }

  void cancelSending() {
    _cancelToken?.cancel('Cancelled by user');
    if (state.status == ChatStatus.loading) {
      emit(state.copyWith(status: ChatStatus.initial));
    }
  }

  void clearChat() {
    _cancelToken?.cancel('Chat cleared');
    emit(const ChatState());
  }

  @override
  Future<void> close() {
    _cancelToken?.cancel('Cubit closed');
    return super.close();
  }
}