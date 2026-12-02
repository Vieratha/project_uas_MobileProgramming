// Sumber data buku lokal (bukan dari API).
// Setiap buku hanya ditulis satu kali di sini, lalu halaman lain mengambilnya
// berdasarkan id, sehingga judul, penulis, dan cover selalu sama di semua halaman.
// 'kategori' (ditampilkan sebagai Genre di Detail Buku) hanya diisi jika ada sumbernya di project.
final List<Map<String, String>> semuaBukuLokal = [
  {
    // Tahun, halaman, deskripsi, dan kategori diambil dari halaman detail dan pembayaran Rumah Lebah (UTS)
    'id': 'rumah-lebah',
    'judul': 'Rumah Lebah',
    'penulis': 'Ruwi Meita',
    'kategori': 'Fiksi',
    'gambar': 'images/assets/rumahlebah.jpg',
    'tahun': '2019',
    'halaman': '284',
    'deskripsi':
        'Mala, gadis kecil berusia enam tahun yang terobsesi dengan ensiklopedia. Dia hanya membaca buku ensiklopedia dan selalu mengurutkan buku satu sampai buku terakhir dari sisi kiri ke sisi kanan. Dia juga tertarik dengan beruang. Di rumah, Mala hanya tinggal bersama orangtuanya, tetapi dia selalu membicarakan enam orang asing yang hidup bersama di dalam rumahnya. Dia selalu takut pada Satira, bersahabat dekat dengan Wilis, berbicara dengan Tante Ana yang suka berdandan, belajar bahasa Spanyol dengan Abuela, dan si Kembar yang hanya bisa mendengar, melihat dan mencatat. Siapakah sebenarnya enam orang asing yang selalu dibicarakan Mala? Rahasia apakah yang dimiliki oleh enam orang asing tersebut?',
  },
  {
    'id': 'atomic-habits',
    'judul': 'Atomic Habits',
    'penulis': 'James Clear',
    'kategori': 'Pengembangan Diri',
    'gambar': 'images/assets/atomichabits.jpg',
  },
  {
    // Genre dari desain Figma Libra (frame Pengelolaan Buku: Connect Group - Spiritual)
    'id': 'connect-group',
    'judul': 'Connect Group',
    'penulis': 'GMS Church',
    'kategori': 'Spiritual',
    'gambar': 'images/assets/connectgroup.png',
  },
  {
    // Buku ini tidak ada di Open Library, jadi semua datanya diambil dari sini.
    // Cover dan penulis dari kartu Lanjutkan Membaca (UTS), genre dari cerita naga di halaman baca UTS.
    'id': 'whether-you-call-me-a-dragon',
    'judul': "Whether You Call Me a Dragon or Not, I'm Going to Sleep",
    'penulis': 'Aseutareuteseu',
    'kategori': 'Fantasi',
    'gambar': 'images/assets/WhetherYouCallMeADragon.png',
  },
  {
    // Genre dari section Home tempat buku ini ditampilkan (Sastra & Fiksi)
    'id': 'twelve-months',
    'judul': 'Twelve Months',
    'penulis': 'Jim Butcher',
    'kategori': 'Fiksi',
    'gambar': 'images/assets/twelvemonths.jpg',
  },
  {
    'id': 'forensic-psychology',
    'judul': 'Forensic Psychology',
    'penulis': 'Connor Whiteley',
    'gambar': 'images/assets/forensicpsychology.jpeg',
  },
  {
    'id': 'time-management',
    'judul': 'Time Management',
    'penulis': 'Sudhir Dixit',
    'gambar': 'images/assets/timemanagement.webp',
  },
  {
    'id': 'kapan-jatuh-cinta',
    'judul': 'Kapan Jatuh Cinta',
    'penulis': 'Hanif Mahaldi',
    'gambar': 'images/assets/kapanjatuhcinta.jpeg',
  },
  {
    'id': 'kurir-jiwa',
    'judul': 'Kurir Jiwa',
    'penulis': 'Hanif Mahaldi',
    'gambar': 'images/assets/kurirjiwa.jpg',
  },
  {
    'id': '108-tanya-jawab',
    'judul': '108 Tanya Jawab',
    'penulis': 'Joko Salim, S.Kom.',
    'gambar': 'images/assets/108jawaban.jpeg',
  },
  {
    'id': 'kebelet-kaya',
    'judul': 'Kebelet Kaya',
    'penulis': 'Mardigu WP',
    'gambar': 'images/assets/kebeletkaya.jpeg',
  },
  {
    // Cover asli belum tersedia, jadi memakai cover Atomic Habits
    'id': 'jangan-belanja',
    'judul': 'Jangan Belanja',
    'penulis': 'Benny Lo',
    'gambar': 'images/assets/atomichabits.jpg',
  },
  {
    'id': 'pulang',
    'judul': 'Pulang',
    'penulis': 'Tere Liye',
    'gambar': 'images/assets/pulang.jpeg',
  },
  {
    'id': 'negeri-para-bedebah',
    'judul': 'Negeri Para Bedebah',
    'penulis': 'Tere Liye',
    'gambar': 'images/assets/negeriparabedebah.jpg',
  },
  {
    'id': 'it-takes-two',
    'judul': 'It Takes Two',
    'penulis': 'Niken Darcy',
    'gambar': 'images/assets/ittakes.jpg',
  },
  {
    'id': 'injustice-gods',
    'judul': 'Injustice: Gods',
    'penulis': 'Brian Buccellato',
    'gambar': 'images/assets/injustice.jpeg',
  },
  {
    'id': 'nightwing',
    'judul': 'Nightwing Vol.',
    'penulis': 'Tom Taylor',
    'gambar': 'images/assets/nightwing.jpg',
  },
  {
    'id': 'injustice-2',
    'judul': 'Injustice 2',
    'penulis': 'Tom Taylor',
    'kategori': 'Komik',
    'gambar': 'images/assets/injustice2.jpg',
  },
  {
    'id': 'guardians',
    'judul': 'Guardians',
    'penulis': 'Brian Michael',
    'gambar': 'images/assets/guardians.webp',
  },
  {
    'id': 'bumi',
    'judul': 'Bumi',
    'penulis': 'Tere Liye',
    'kategori': 'Fiksi',
    'gambar': 'images/assets/Bumi.jpg',
  },
  {
    'id': 'laskar-pelangi',
    'judul': 'Laskar Pelangi',
    'penulis': 'Andrea Hirata',
    'kategori': 'Fiksi',
    'gambar': 'images/assets/LaskarPelangi.jpg',
  },
  {
    'id': 'negeri-5-menara',
    'judul': 'Negeri 5 Menara',
    'penulis': 'Ahmad Fuadi',
    'kategori': 'Fiksi',
    'gambar': 'images/assets/Negeri5Menara.jpg',
  },
  {
    'id': 'psychology-of-money',
    'judul': 'The Psychology of Money',
    'penulis': 'Morgan Housel',
    'kategori': 'Keuangan',
    'gambar': 'images/assets/Psychology.jpg',
  },
];

// Mengambil beberapa buku berdasarkan id, urutannya mengikuti daftar id
List<Map<String, String>> ambilBuku(List<String> daftarId) {
  return daftarId.map((id) {
    return semuaBukuLokal.firstWhere((buku) => buku['id'] == id);
  }).toList();
}
