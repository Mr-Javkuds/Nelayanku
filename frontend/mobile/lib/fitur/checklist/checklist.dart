import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/sesi_provider.dart';
import '../../data/database_lokal.dart';
import '../../data/database_provider.dart';
import '../../data/layanan_checklist_lokal.dart';
import '../../data/tabel_pelayaran.dart';

String _idKapal(Ref ref) =>
    ref.watch(sesiProvider.select((s) => s?.idKapal)) ?? '';

final layananChecklistProvider = Provider<LayananChecklistLokal>(
  (ref) =>
      LayananChecklistLokal(ref.watch(databaseLokalProvider), _idKapal(ref)),
);

/// `null` bila pelayarannya tidak ada atau milik kapal lain.
final pelayaranChecklistProvider = StreamProvider.autoDispose
    .family<DataPelayaran?, String>(
      (ref, id) => ref
          .watch(databaseLokalProvider)
          .pantauPelayaran(idLokal: id, idKapal: _idKapal(ref))
          .map((hasil) => hasil?.pelayaran),
      retry: (_, _) => null,
    );

final itemChecklistProvider = StreamProvider.autoDispose
    .family<List<DataChecklist>, String>(
      (ref, id) => ref.watch(layananChecklistProvider).pantau(id),
      retry: (_, _) => null,
    );

/// Item Dikecualikan tanpa alasan dianggap belum siap (D04).
int jumlahBelumSiap(List<DataChecklist> semua) => semua
    .where(
      (i) =>
          i.status != NilaiStatusChecklist.siap &&
          !(i.status == NilaiStatusChecklist.dikecualikan &&
              (i.alasanPengecualian ?? '').trim().isNotEmpty),
    )
    .length;
