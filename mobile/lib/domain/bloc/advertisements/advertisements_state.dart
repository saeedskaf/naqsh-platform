part of 'advertisements_bloc.dart';

@immutable
sealed class AdvertisementsState {}

final class AdvertisementsInitial extends AdvertisementsState {}

final class AdvertisementsLoading extends AdvertisementsState {}

final class AdvertisementsLoaded extends AdvertisementsState {
  final List<Advertisement> advertisements;

  AdvertisementsLoaded({required this.advertisements});

  AdvertisementsLoaded copyWith({List<Advertisement>? advertisements}) {
    return AdvertisementsLoaded(
      advertisements: advertisements ?? this.advertisements,
    );
  }
}

final class AdvertisementsFailure extends AdvertisementsState {
  final String error;

  AdvertisementsFailure(this.error);
}
