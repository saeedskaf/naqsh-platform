import 'package:bloc/bloc.dart';
import 'package:flutter/foundation.dart';
import 'package:naqsh/domain/models/response/advertisements_response.dart';
import 'package:naqsh/domain/services/advertisements_services.dart';

part 'advertisements_event.dart';
part 'advertisements_state.dart';

class AdvertisementsBloc
    extends Bloc<AdvertisementsEvent, AdvertisementsState> {
  AdvertisementsBloc() : super(AdvertisementsInitial()) {
    on<OnFetchAdsEvent>(_onFetchAds);
  }

  Future<void> _onFetchAds(
    OnFetchAdsEvent event,
    Emitter<AdvertisementsState> emit,
  ) async {
    // Only show loading if we don't have ads already
    if (state is! AdvertisementsLoaded) {
      emit(AdvertisementsLoading());
    }

    try {
      final ads = await advertisementsServices.fetchAds();
      emit(AdvertisementsLoaded(advertisements: ads));
    } catch (e) {
      // If we already have ads, keep them on error (silent refresh fail)
      if (state is AdvertisementsLoaded) {
        debugPrint('Failed to refresh ads: $e');
        return;
      }
      emit(AdvertisementsFailure(_formatError(e)));
    }
  }

  String _formatError(Object error) {
    final message = error.toString();
    if (message.startsWith('Exception: ')) {
      return message.substring(11);
    }
    return message;
  }
}
