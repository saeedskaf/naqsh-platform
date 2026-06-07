part of 'advertisements_bloc.dart';

@immutable
sealed class AdvertisementsEvent {}

class OnFetchAdsEvent extends AdvertisementsEvent {}
