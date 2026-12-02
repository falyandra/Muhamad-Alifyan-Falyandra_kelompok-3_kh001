/// Konfigurasi praktikum.
///
/// GANTI [nimId] sesuai ketentuan praktikum (angka yang diturunkan dari NIM).
/// - ID User baru (POST)  = nimId
/// - ID Admin             = 2000 + nimId  (rumus 2000 + N)
class PracticumConfig {
  static const int nimId = 11;

  static int get userIdFromNim => nimId;
  static int get adminId => 2000 + nimId;
}
