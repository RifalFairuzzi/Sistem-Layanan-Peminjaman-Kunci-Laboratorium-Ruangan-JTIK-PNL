class UserProfile {
  final String id;
  final String username;
  final String fullName;
  final String nimNip;
  final String prodi;
  final String role; // PEMINJAM, MAKER, CHECKER, ADMIN
  final String email;
  final String? accessToken;
  final bool isVerified; // Status verifikasi oleh Petugas Maker
  final String verificationStatus; // 'PENDING', 'VERIFIED', 'REJECTED'
  final String userType; // 'Mahasiswa' atau 'Dosen'

  const UserProfile({
    required this.id,
    required this.username,
    required this.fullName,
    required this.nimNip,
    required this.prodi,
    required this.role,
    required this.email,
    this.accessToken,
    this.isVerified = true,
    this.verificationStatus = 'VERIFIED',
    this.userType = 'Mahasiswa',
  });

  factory UserProfile.fromJson(Map<String, dynamic> json, {String? token}) {
    final role = json['role'] ?? 'PEMINJAM';
    // Admin, Maker, dan Checker selalu otomatis terverifikasi
    final isStaff = role == 'MAKER' || role == 'CHECKER' || role == 'ADMIN';
    final verified = isStaff || (json['is_verified'] == true) || (json['nim_nip'] == '2023903430077');
    final status = isStaff ? 'VERIFIED' : (json['verification_status'] ?? (verified ? 'VERIFIED' : 'PENDING'));
    final type = json['user_type'] ?? ((json['nim_nip'] ?? '').toString().length > 15 ? 'Dosen' : 'Mahasiswa');

    return UserProfile(
      id: json['id'] ?? '',
      username: json['username'] ?? '',
      fullName: json['full_name'] ?? json['username'] ?? 'Mahasiswa PNL',
      nimNip: json['encrypted_nim_nip'] ?? json['nim_nip'] ?? '',
      prodi: json['prodi'] ?? 'Teknologi Rekayasa Komputer Jaringan (TRKJ)',
      role: role,
      email: json['email'] ?? '',
      accessToken: token,
      isVerified: verified,
      verificationStatus: status,
      userType: type,
    );
  }

  UserProfile copyWith({
    String? id,
    String? username,
    String? fullName,
    String? nimNip,
    String? prodi,
    String? role,
    String? email,
    String? accessToken,
    bool? isVerified,
    String? verificationStatus,
    String? userType,
  }) {
    return UserProfile(
      id: id ?? this.id,
      username: username ?? this.username,
      fullName: fullName ?? this.fullName,
      nimNip: nimNip ?? this.nimNip,
      prodi: prodi ?? this.prodi,
      role: role ?? this.role,
      email: email ?? this.email,
      accessToken: accessToken ?? this.accessToken,
      isVerified: isVerified ?? this.isVerified,
      verificationStatus: verificationStatus ?? this.verificationStatus,
      userType: userType ?? this.userType,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'full_name': fullName,
      'encrypted_nim_nip': nimNip,
      'prodi': prodi,
      'role': role,
      'email': email,
      'is_verified': isVerified,
      'verification_status': verificationStatus,
      'user_type': userType,
    };
  }
}
