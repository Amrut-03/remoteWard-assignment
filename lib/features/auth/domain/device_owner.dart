import 'package:equatable/equatable.dart';

/// The person who signed in with Google and runs this device. They collect
/// feedback from others; they are not the reporter.
class DeviceOwner extends Equatable {
  const DeviceOwner({required this.uid, required this.email, this.displayName, this.photoUrl});

  final String uid;
  final String email;
  final String? displayName;
  final String? photoUrl;

  String get name => (displayName?.trim().isNotEmpty ?? false) ? displayName!.trim() : email.split('@').first;

  String get firstName => name.split(' ').first;

  String get initials {
    final parts = name.split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  @override
  List<Object?> get props => [uid, email, displayName, photoUrl];
}
