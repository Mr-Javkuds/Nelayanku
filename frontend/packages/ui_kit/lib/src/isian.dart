import 'package:material_ui/material_ui.dart';

import 'format.dart';
import 'huruf.dart';
import 'ikon.dart';
import 'ukuran.dart';
import 'warna.dart';

/// Kolom teks satu baris, atau beberapa baris bila [baris] lebih dari 1.
class IsianTeks extends StatelessWidget {
  const IsianTeks({
    super.key,
    required this.label,
    required this.controller,
    this.wajib = false,
    this.petunjuk,
    this.bantuan,
    this.galat,
    this.baris = 1,
    this.batasHuruf,
    this.aktif = true,
    this.jenisKeyboard,
    this.ikonKanan,
    this.onBerubah,
    this.onSelesai,
  });

  final String label;
  final TextEditingController controller;
  final bool wajib;
  final String? petunjuk;
  final String? bantuan;

  /// Pesan galat. Bila diisi, garis tepi menjadi merah.
  final String? galat;
  final int baris;

  /// Bila diisi, jumlah huruf tampil di bawah kolom, misalnya `41/500`.
  final int? batasHuruf;
  final bool aktif;
  final TextInputType? jenisKeyboard;

  /// Hiasan di kanan kolom, misalnya kaca pembesar untuk pencarian.
  final IconData? ikonKanan;
  final ValueChanged<String>? onBerubah;
  final ValueChanged<String>? onSelesai;

  @override
  Widget build(BuildContext context) {
    return _Rangka(
      label: label,
      wajib: wajib,
      bantuan: bantuan,
      galat: galat,
      controller: controller,
      batasHuruf: batasHuruf,
      child: TextField(
        controller: controller,
        enabled: aktif,
        minLines: baris,
        maxLines: baris == 1 ? 1 : null,
        maxLength: batasHuruf,
        keyboardType: jenisKeyboard,
        style: _gayaIsi(aktif),
        decoration: _hiasan(
          adaGalat: galat != null,
          aktif: aktif,
          petunjuk: petunjuk,
          ikonKanan: ikonKanan == null
              ? null
              : Icon(ikonKanan, size: _ukuranIkon),
        ),
        onChanged: onBerubah,
        onSubmitted: onSelesai,
      ),
    );
  }
}

/// Kolom angka yang otomatis memberi titik ribuan.
///
/// Isi awal dibuat dengan [formatAngka], dan nilainya dibaca dari [onBerubah]
/// atau [bacaAngka]. Untuk berat, pakai `desimal: 2` supaya nilainya langsung
/// dalam perseratus kg.
class IsianAngka extends StatelessWidget {
  const IsianAngka({
    super.key,
    required this.label,
    required this.controller,
    this.desimal = 0,
    this.wajib = false,
    this.petunjuk,
    this.bantuan,
    this.galat,
    this.aktif = true,
    this.satuan,
    this.onBerubah,
  });

  /// Satuan yang tetap ditulis di label, misalnya `Berat (kg)`. Untuk satuan
  /// yang berbeda-beda, pakai [satuan].
  final String label;
  final TextEditingController controller;
  final int desimal;
  final bool wajib;
  final String? petunjuk;
  final String? bantuan;
  final String? galat;
  final bool aktif;

  /// Tulisan di kanan kolom, misalnya `liter`.
  final String? satuan;
  final ValueChanged<int?>? onBerubah;

  @override
  Widget build(BuildContext context) {
    final satuan = this.satuan;

    return _Rangka(
      label: label,
      wajib: wajib,
      bantuan: bantuan,
      galat: galat,
      child: TextField(
        controller: controller,
        enabled: aktif,
        keyboardType: TextInputType.numberWithOptions(decimal: desimal > 0),
        inputFormatters: [PemformatAngka(desimal: desimal)],
        style: _gayaIsi(aktif),
        decoration: _hiasan(
          adaGalat: galat != null,
          aktif: aktif,
          petunjuk: petunjuk,
          ikonKanan: satuan == null || satuan.isEmpty ? null : _Satuan(satuan),
        ),
        onChanged: (teks) => onBerubah?.call(bacaAngka(teks, desimal: desimal)),
      ),
    );
  }
}

class _Satuan extends StatelessWidget {
  const _Satuan(this.teks);

  final String teks;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: Jarak.sm, right: Jarak.lg),
      child: Align(
        alignment: Alignment.centerRight,
        widthFactor: 1,
        heightFactor: 1,
        child: ConstrainedBox(
          // Satuan yang panjang tidak boleh menghabiskan tempat angkanya.
          constraints: const BoxConstraints(maxWidth: 72),
          child: Text(
            teks,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Huruf.bodyMd.copyWith(color: Warna.onSurfaceVariant),
          ),
        ),
      ),
    );
  }
}

/// Kolom kata sandi dengan tombol untuk melihat isinya.
class IsianSandi extends StatefulWidget {
  const IsianSandi({
    super.key,
    required this.label,
    required this.controller,
    this.wajib = false,
    this.bantuan,
    this.galat,
    this.aktif = true,
    this.onBerubah,
    this.onSelesai,
  });

  final String label;
  final TextEditingController controller;
  final bool wajib;
  final String? bantuan;
  final String? galat;
  final bool aktif;
  final ValueChanged<String>? onBerubah;
  final ValueChanged<String>? onSelesai;

  @override
  State<IsianSandi> createState() => _IsianSandiState();
}

class _IsianSandiState extends State<IsianSandi> {
  bool _terlihat = false;

  @override
  Widget build(BuildContext context) {
    return _Rangka(
      label: widget.label,
      wajib: widget.wajib,
      bantuan: widget.bantuan,
      galat: widget.galat,
      child: TextField(
        controller: widget.controller,
        enabled: widget.aktif,
        obscureText: !_terlihat,
        autocorrect: false,
        enableSuggestions: false,
        style: _gayaIsi(widget.aktif),
        decoration: _hiasan(
          adaGalat: widget.galat != null,
          aktif: widget.aktif,
          ikonKanan: IconButton(
            tooltip: _terlihat ? 'Sembunyikan kata sandi' : 'Lihat kata sandi',
            onPressed: widget.aktif
                ? () => setState(() => _terlihat = !_terlihat)
                : null,
            icon: Icon(
              _terlihat ? Ikon.visibilityOff : Ikon.visibility,
              size: _ukuranIkon,
            ),
          ),
        ),
        onChanged: widget.onBerubah,
        onSubmitted: widget.onSelesai,
      ),
    );
  }
}

/// Kolom tanggal, atau tanggal dan jam bila [denganJam] bernilai benar.
class IsianTanggal extends StatelessWidget {
  const IsianTanggal({
    super.key,
    required this.label,
    required this.nilai,
    required this.onPilih,
    required this.palingAwal,
    required this.palingAkhir,
    this.denganJam = false,
    this.wajib = false,
    this.petunjuk = 'Pilih tanggal',
    this.bantuan,
    this.galat,
    this.aktif = true,
    this.onKosongkan,
  });

  final String label;

  /// Waktu lokal. Ubah ke UTC dengan `toUtc()` saat disimpan.
  final DateTime? nilai;
  final ValueChanged<DateTime> onPilih;
  final DateTime palingAwal;
  final DateTime palingAkhir;
  final bool denganJam;
  final bool wajib;
  final String petunjuk;
  final String? bantuan;
  final String? galat;
  final bool aktif;

  /// Bila diisi, tanggal yang sudah dipilih bisa dikosongkan lagi. Untuk kolom
  /// yang tidak wajib.
  final VoidCallback? onKosongkan;

  Future<void> _pilih(BuildContext context) async {
    var awal = nilai ?? DateTime.now();
    if (awal.isBefore(palingAwal)) awal = palingAwal;
    if (awal.isAfter(palingAkhir)) awal = palingAkhir;

    final tanggal = await showDatePicker(
      context: context,
      initialDate: awal,
      firstDate: palingAwal,
      lastDate: palingAkhir,
      helpText: label,
      cancelText: 'Batal',
      confirmText: 'Pilih',
    );
    if (tanggal == null || !context.mounted) return;
    if (!denganJam) {
      onPilih(tanggal);
      return;
    }

    final jam = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(awal),
      helpText: label,
      cancelText: 'Batal',
      confirmText: 'Pilih',
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (jam == null) return;
    onPilih(
      DateTime(tanggal.year, tanggal.month, tanggal.day, jam.hour, jam.minute),
    );
  }

  @override
  Widget build(BuildContext context) {
    final waktu = nilai;
    final String teks;
    if (waktu == null) {
      teks = petunjuk;
    } else {
      teks = denganJam ? formatTanggalJam(waktu) : formatTanggal(waktu);
    }

    return _Rangka(
      label: label,
      wajib: wajib,
      bantuan: bantuan,
      galat: galat,
      child: Semantics(
        button: true,
        enabled: aktif,
        child: InkWell(
          onTap: aktif ? () => _pilih(context) : null,
          borderRadius: BorderRadius.circular(Sudut.dasar),
          child: InputDecorator(
            decoration: _hiasan(
              adaGalat: galat != null,
              aktif: aktif,
              ikonKanan: waktu != null && aktif && onKosongkan != null
                  ? IconButton(
                      tooltip: 'Kosongkan $label',
                      onPressed: onKosongkan,
                      icon: const Icon(Ikon.close, size: _ukuranIkon),
                    )
                  : Icon(denganJam ? Ikon.schedule : Ikon.event),
            ),
            child: Text(
              teks,
              style: waktu == null
                  ? Huruf.bodyLg.copyWith(color: Warna.onSurfaceVariant)
                  : _gayaIsi(aktif),
            ),
          ),
        ),
      ),
    );
  }
}

/// Kolom untuk memilih satu dari beberapa pilihan.
class IsianPilihan<T> extends StatelessWidget {
  const IsianPilihan({
    super.key,
    required this.label,
    required this.nilai,
    required this.pilihan,
    required this.onPilih,
    this.wajib = false,
    this.petunjuk = 'Pilih',
    this.bantuan,
    this.galat,
    this.aktif = true,
  });

  final String label;
  final T? nilai;

  /// Nilai dan tulisannya, urut sesuai yang ditampilkan.
  final Map<T, String> pilihan;
  final ValueChanged<T> onPilih;
  final bool wajib;
  final String petunjuk;
  final String? bantuan;
  final String? galat;
  final bool aktif;

  @override
  Widget build(BuildContext context) {
    return _Rangka(
      label: label,
      wajib: wajib,
      bantuan: bantuan,
      galat: galat,
      child: DropdownButtonFormField<T>(
        initialValue: pilihan.containsKey(nilai) ? nilai : null,
        isExpanded: true,
        style: _gayaIsi(aktif),
        dropdownColor: Warna.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(Sudut.dasar),
        icon: const Icon(Ikon.expandMore, color: Warna.onSurfaceVariant),
        hint: Text(
          petunjuk,
          style: Huruf.bodyLg.copyWith(color: Warna.onSurfaceVariant),
        ),
        decoration: _hiasan(adaGalat: galat != null, aktif: aktif),
        items: [
          for (final MapEntry(:key, :value) in pilihan.entries)
            DropdownMenuItem(
              value: key,
              child: Text(value, overflow: TextOverflow.ellipsis),
            ),
        ],
        onChanged: aktif
            ? (baru) {
                if (baru != null) onPilih(baru);
              }
            : null,
      ),
    );
  }
}

/// Susunan yang sama untuk semua kolom: label, kolom, lalu galat atau bantuan.
class _Rangka extends StatelessWidget {
  const _Rangka({
    required this.label,
    required this.wajib,
    required this.bantuan,
    required this.galat,
    required this.child,
    this.controller,
    this.batasHuruf,
  });

  final String label;
  final bool wajib;
  final String? bantuan;
  final String? galat;
  final Widget child;
  final TextEditingController? controller;
  final int? batasHuruf;

  @override
  Widget build(BuildContext context) {
    final keterangan = galat ?? bantuan;
    final controller = this.controller;
    final gayaKecil = Huruf.bodySm.copyWith(color: Warna.onSurfaceVariant);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      spacing: Jarak.sm,
      children: [
        Text(
          wajib ? '$label*' : label,
          style: Huruf.labelLg.copyWith(color: Warna.onSurfaceVariant),
        ),
        child,
        if (keterangan != null || batasHuruf != null)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: Jarak.sm,
            children: [
              Expanded(
                child: Semantics(
                  liveRegion: galat != null,
                  child: Text(
                    keterangan ?? '',
                    style: galat == null
                        ? gayaKecil
                        : gayaKecil.copyWith(color: Warna.error),
                  ),
                ),
              ),
              if (batasHuruf != null && controller != null)
                ValueListenableBuilder(
                  valueListenable: controller,
                  builder: (context, isi, _) => Text(
                    '${isi.text.characters.length}/$batasHuruf',
                    style: gayaKecil,
                  ),
                ),
            ],
          ),
      ],
    );
  }
}

TextStyle _gayaIsi(bool aktif) {
  return Huruf.bodyLg.copyWith(color: aktif ? Warna.onSurface : Warna.outline);
}

/// Ditulis karena kolom rapat (`isDense`) mengecilkan ikon menjadi 18.
const _ukuranIkon = 24.0;

InputDecoration _hiasan({
  required bool adaGalat,
  required bool aktif,
  String? petunjuk,
  Widget? ikonKanan,
}) {
  OutlineInputBorder garis(Color warna, double tebal) {
    return OutlineInputBorder(
      // Bawaannya 4, membuat isi kolom bergeser dari Figma.
      gapPadding: 0,
      borderRadius: BorderRadius.circular(Sudut.dasar),
      borderSide: BorderSide(color: warna, width: tebal),
    );
  }

  return InputDecoration(
    enabled: aktif,
    isDense: true,
    visualDensity: VisualDensity.standard,
    contentPadding: const EdgeInsets.symmetric(
      horizontal: Jarak.lg,
      vertical: 14,
    ),
    filled: true,
    fillColor: aktif ? Warna.surfaceContainerLowest : Warna.surfaceContainer,
    hoverColor: Colors.transparent,
    hintText: petunjuk,
    hintStyle: Huruf.bodyLg.copyWith(color: Warna.onSurfaceVariant),
    hintMaxLines: 3,
    counterText: '',
    suffixIcon: ikonKanan,
    suffixIconColor: Warna.onSurfaceVariant,
    suffixIconConstraints: const BoxConstraints(
      minWidth: Sentuh.minimal,
      minHeight: Sentuh.minimal,
    ),
    enabledBorder: adaGalat
        ? garis(Warna.error, 2)
        : garis(Warna.outlineVariant, 1),
    focusedBorder: garis(adaGalat ? Warna.error : Warna.primary, 2),
    disabledBorder: garis(Warna.outlineVariant, 1),
  );
}
