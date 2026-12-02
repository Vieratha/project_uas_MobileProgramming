// Isi bacaan untuk halaman Baca Buku.
// Sesuai ketentuan UAS, fitur membaca cukup berupa tampilan (mockup),
// jadi buku pada umumnya memakai 5 bab cuplikan pendek yang ditulis sendiri untuk Libra Mobile.
// Kata {judul} diganti dengan judul buku yang sedang dibaca.
// Buku yang punya isi sendiri (lihat isiBacaanNaga di bawah) memakai isinya masing-masing.

// Mengambil isi bacaan sesuai buku, buku lain memakai isi cuplikan umum
List<Map<String, dynamic>> ambilIsiBacaan(String idBuku) {
  if (idBuku == 'whether-you-call-me-a-dragon') {
    return isiBacaanNaga;
  }
  return isiBacaan;
}

const List<Map<String, dynamic>> isiBacaan = [
  {
    'judul': 'Bab 1: Halaman Pertama',
    'paragraf': [
      'Setiap buku dimulai dari satu halaman yang dibuka dengan rasa penasaran. '
          'Begitu juga dengan {judul}. Halaman pertama mengajak pembaca berhenti sejenak '
          'dari kesibukan dan masuk ke dunia yang disusun oleh penulisnya.',
      'Pada bagian awal ini, pembaca diperkenalkan pada suasana dan gagasan utama buku. '
          'Tidak semua hal dijelaskan sekaligus, karena sebuah cerita yang baik selalu '
          'menyisakan pertanyaan untuk dijawab di bab-bab berikutnya.',
      'Bacalah perlahan. Tandai bagian yang menarik, lalu lanjutkan ke bab berikutnya '
          'saat kamu sudah siap.',
    ],
  },
  {
    'judul': 'Bab 2: Mengenal Lebih Dekat',
    'paragraf': [
      'Bab kedua membawa pembaca lebih dekat dengan isi {judul}. Tokoh, tempat, atau '
          'konsep yang sebelumnya hanya disebut sekilas kini mulai dijelaskan dengan lebih jelas.',
      'Di sinilah biasanya pembaca mulai merasa terhubung. Ada bagian yang terasa akrab, '
          'ada juga bagian yang membuat kita berpikir ulang tentang hal yang selama ini dianggap biasa.',
      'Membaca bukan hanya soal menyelesaikan halaman, tetapi juga memahami apa yang '
          'ingin disampaikan oleh penulis.',
    ],
  },
  {
    'judul': 'Bab 3: Titik Balik',
    'paragraf': [
      'Setiap perjalanan memiliki titik balik. Dalam {judul}, bagian ini menjadi momen '
          'ketika keadaan mulai berubah dan pembaca diajak melihat sesuatu dari sudut pandang baru.',
      'Perubahan itu tidak selalu besar. Kadang hanya sebuah keputusan kecil, sebuah '
          'percakapan, atau sebuah kesadaran yang muncul di saat yang tepat.',
      'Bab ini cocok dibaca dengan tenang, karena detail kecilnya akan berguna untuk '
          'memahami bab-bab selanjutnya.',
    ],
  },
  {
    'judul': 'Bab 4: Menyusun Kembali',
    'paragraf': [
      'Setelah titik balik, {judul} mengajak pembaca menyusun kembali potongan-potongan '
          'yang sudah ditemukan. Hal-hal yang awalnya terpisah mulai terlihat saling berhubungan.',
      'Pembaca yang mengikuti dari awal akan menemukan banyak benang merah di bagian ini. '
          'Pertanyaan dari bab pertama perlahan mulai mendapatkan jawabannya.',
      'Jika ada bagian yang terlewat, kamu selalu bisa kembali ke bab sebelumnya melalui '
          'pilihan bab di bagian atas halaman.',
    ],
  },
  {
    'judul': 'Bab 5: Halaman Terakhir',
    'paragraf': [
      'Bab terakhir cuplikan ini menutup perjalanan singkat bersama {judul}. Tidak semua '
          'cerita harus berakhir dengan jawaban, karena beberapa buku justru meninggalkan '
          'pertanyaan baru untuk direnungkan.',
      'Terima kasih sudah membaca bersama Libra Mobile. Semoga cuplikan ini membuatmu '
          'ingin mengenal buku ini lebih jauh.',
      'Kamu dapat kembali ke halaman ini kapan saja melalui tombol Lanjutkan Membaca di Beranda.',
    ],
  },
];

// Isi khusus buku 'Whether You Call Me a Dragon or Not, I'm Going to Sleep'.
// Teks diambil dari dokumen tulisan pemilik project (Prolog dan Bab 1, terjemahan bahasa Indonesia).
// Dokumen hanya berisi Prolog dan Bab 1, jadi Bab 1 dibagi menjadi 4 bagian agar tetap 5 bagian
// seperti buku lain. Tidak ada cerita tambahan di luar dokumen.
const List<Map<String, dynamic>> isiBacaanNaga = [
  {
    'judul': 'Prolog',
    'paragraf': [
      '"Oh, Naga Pelindung Agung! Apakah Anda sedang tidur?"',
      'Seseorang membangunkanku lagi. Menyebalkan. Aku masih mengantuk. Sudah berkali-kali kubilang jangan membangunkanku selama masa hibernasi. Kenapa mereka terus saja membangunkanku dan membuat keributan?!',
      'Bukankah aku sudah melindungi kalian selama ribuan tahun? Apa tidak seharusnya sekarang kalian berhenti menggangguku? Aku bahkan sudah membantu kalian sejak kalian belum bisa berbicara dengan benar!',
      '"Naga Pelindung Agung!!!"',
      'Ah, sial! Aku bangun! Aku bangun!!! Kalian manusia benar-benar seperti lalat yang menyebalkan!!',
      'Andai saja dulu aku tidak tergoda oleh makhluk yang disebut dewa itu, aku tidak perlu menghadapi semua gangguan ini.',
      'Bagaimana aku bisa bereinkarnasi menjadi naga di dunia lain, lalu harus menghadapi manusia-manusia yang menyebalkan seperti nyamuk pada malam musim panas.... Kisahnya cukup panjang untuk diceritakan.',
      'Sebuah kisah panjang yang dimulai tepat setelah dunia ini diciptakan.',
    ],
  },
  {
    'judul': 'Bab 1 — Pertemuan dengan Sang Dewa (1)',
    'paragraf': [
      'Sebelum melanjutkan membaca, perlu diingat bahwa ini adalah karya fiksi. Jangan selalu menghubungkannya dengan kehidupan nyata, seperti akal sehat, agama, dan sebagainya.',
      'Seperti yang akan kalian lihat nanti, beberapa hal mungkin tidak sesuai dengan apa yang kalian yakini di dunia nyata. Ini hanyalah fiksi, jadi jangan tersinggung.',
      'Apa sebenarnya dewa itu?',
      'Sebelumnya aku tidak pernah memikirkannya secara mendalam. Namun, kali ini aku bisa memastikan bahwa sesuatu yang berada di hadapanku adalah seorang dewa.',
      'Bentuknya menyerupai manusia, tetapi tubuhnya seolah tersusun dari alam semesta. Sungguh makhluk yang aneh.',
      'Hanya dengan melihatnya saja sudah terasa begitu mengintimidasi dan luar biasa. Kalau ini bukan dewa, lalu apa lagi?',
      '"Oh, kau sudah membuka mata. Aku sudah menunggumu cukup lama."',
      'Dan kemudian ia berbicara dengan nada yang terlalu akrab! Seolah-olah sedang berbincang dengan teman dekatnya sendiri!',
      '"Ada banyak hal yang ingin kusampaikan, tetapi sekarang semuanya mungkin tidak akan berarti bagimu. Jadi, aku hanya akan mengatakan hal-hal yang diperlukan."',
      'Dewa tanpa wajah itu tersenyum.',
      'Tunggu, ia tidak punya mata ataupun mulut. Lalu bagaimana aku bisa tahu kalau ia sedang tersenyum? Apa? Sebenarnya apa yang sedang terjadi?!',
      '"Aku telah menciptakan sebuah dunia. Apakah kau bersedia bereinkarnasi ke sana?"',
      'Reinkarnasi...? Apa ini semacam cerita bergenre reinkarnasi?',
      'Bukankah tren seperti itu sudah berlalu? Rasanya agak ketinggalan zaman, bukan?!',
      '"Tentu saja, kau boleh menolak tawaranku. Namun, jika begitu..."',
      'Dewa itu menggerakkan tangannya dan menggambar sebuah persegi panjang. Bentuk tersebut kemudian memancarkan cahaya aneh dan memperlihatkan sebuah pemandangan yang berbeda.',
      '"Namun, tubuhmu di dunia asal sudah meninggal."',
      'Apa?',
      '"Henti jantung mendadak. Kau meninggal akibat serangan jantung saat sedang tidur, jadi tidak ada yang bisa kau lakukan."',
      'Aku... sudah mati?',
      'Bahkan sebelum benar-benar mencapai sesuatu, tepat ketika aku baru mulai menapaki kehidupan bermasyarakat...?',
      '"Jadi, bagaimana keputusanmu? Apakah kau menerima tawaranku?"',
      'Kalau aku memang sudah mati... sepertinya tidak ada pilihan lain selain menerimanya. Sial...',
      '"Ya. Kau sudah membuat pilihan yang tepat. Aku telah menyiapkan tubuh terbaik untukmu. Aku yakin kau akan menyukainya."',
      'Namun, kenapa dewa ini menawarkan hal seperti itu kepadaku? Kenapa harus aku? Apakah ada tujuan tertentu?',
      '"Tujuan? Tidak ada. Aku hanya ingin kau menjalani kehidupan yang menyenangkan dan bahagia."',
      'Setelah mengatakan itu, dewa tersebut berpikir sejenak sebelum menambahkan sesuatu.',
      '"Namun, kalau aku mengirimmu begitu saja tanpa memberikan apa pun, mungkin kau tidak akan memiliki motivasi... Baiklah! Aku akan memberimu satu syarat."',
      'Syarat?',
      '"Jika kau berhasil mencapai sesuatu di dunia itu dan merasa benar-benar puas dengannya, aku akan mengabulkan satu permintaanmu."',
      'Satu permintaan?',
      '"Apa pun yang kau inginkan. Aku hanya akan mengabulkan satu permintaan. Jika kau ingin kembali ke dunia asalmu, aku juga bisa mewujudkannya."',
      'Kembali ke dunia asalku...?',
      '"Namun, aku akan sangat ketat dalam menilainya. Kau harus benar-benar merasa puas dari lubuk hatimu, sampai merasa bahwa tidak ada hal lain yang bisa lebih baik dari itu. Tentu saja, itu tidak akan mudah."',
      'Setelah mengatakan hal tersebut, dewa itu bertepuk tangan pelan. Tiba-tiba, tanah di bawah kakiku menghilang.',
      '"Selamat menikmati perjalananmu!"',
      'Saat terjatuh ke dalam jurang yang sangat dalam, jiwaku mulai melayang entah ke mana. Di tengah kegelapan tanpa batas yang mengelilingiku, aku akhirnya kehilangan kesadaran.',
    ],
  },
  {
    'judul': 'Bab 1 — Pertemuan dengan Sang Dewa (2)',
    'paragraf': [
      '[Dewa Pencipta dunia ini. Terdapat berbagai pendapat mengenai alasan dewa tanpa nama ini menciptakan dunia, tetapi tidak ada fakta yang berhasil diungkapkan.\nNaga Pelindung Kerajaan, yang dikenal sebagai ciptaan pertama sekaligus makhluk cerdas pertama, juga tidak mengetahui maksud sang dewa. Pada dasarnya, tidak seorang pun di dunia ini yang mengetahui tujuan sebenarnya dari sang Dewa Pencipta.\nMungkin saja sang Dewa Pencipta hanya menginginkan sebuah dunia tempat semua ciptaannya dapat hidup sesuai kehendak mereka.\nSejarawan Edward Rochus]',
      'Aku pernah membaca sebuah kalimat dalam sebuah buku.',
      '"Seekor burung berjuang untuk keluar dari telurnya. Telur adalah dunia bagi burung tersebut. Siapa pun yang ingin dilahirkan harus menghancurkan sebuah dunia."',
      'Sepertinya... kalimat itu berasal dari buku Demian, bukan? Masih ada kelanjutannya, tetapi itu tidak penting sekarang.',
      'Aku sedang mengalami kalimat tersebut secara harfiah, tanpa kiasan sedikit pun.',
      'Dunia yang mengelilingiku. Aku sedang berusaha keras mendorong dinding dunia yang begitu kokoh ini.',
      'Aku yang belum dilahirkan harus menghancurkan dunia ini agar bisa terlahir.',
      'Hmm... Apakah aku sebuah telur? Seekor burung? Kadal? Melihat aku memiliki anggota tubuh, sepertinya aku bukan ular.',
      'Dewa itu bilang telah menyiapkan tubuh terbaik untukku... Berarti bukan manusia, melainkan seekor hewan?!',
      'Di antara makhluk yang lahir dari telur, tubuh terbaik mungkin hanya bisa dimiliki oleh... makhluk dari legenda, seekor naga.',
      'Yah, fantasi mungkin dianggap sebagai sesuatu yang tidak masuk akal. Namun, sejak aku berhadapan dengan seorang dewa, batas antara kenyataan dan ketidaknyataan sudah tidak berarti lagi.',
      'Tubuh terbaik atau apa pun itu, aku akan mengetahuinya setelah berhasil dilahirkan.',
      'Aku mengerahkan seluruh tenagaku untuk mendorong dinding yang mengurungku.',
      'Aku menggeliat dan memutar tubuhku di dalam ruang sempit itu. Akhirnya, telur yang menyelimutiku mulai menunjukkan sebuah retakan kecil.',
      'Sebuah garis yang sangat samar. Sedikit cahaya menyelinap masuk, hampir tidak terlihat kecuali jika diperhatikan dengan saksama.',
      'Itulah awal dari segalanya.',
      'Saat aku terus mendorong sekuat tenaga, garis tipis tersebut semakin memanjang, bercabang, dan melebar.',
      'Akhirnya, dunia yang menyelimutiku mulai pecah dan hancur.',
      'Dengan cahaya yang menyilaukan dan embusan angin dingin, aku berhasil keluar dari dunia telur itu dan menghadapi dunia yang baru.',
      'Halo, Dunia!',
      'Sebuah sapaan untuk dunia yang baru.',
      'Dan sejak saat itu, dunia yang sebelumnya diam mulai bergerak.',
    ],
  },
  {
    'judul': 'Bab 1 — Pertemuan dengan Sang Dewa (3)',
    'paragraf': [
      'Aku terlahir sebagai seekor naga dengan sisik berwarna perak.',
      'Tubuhku masih kecil, dengan kepala yang relatif besar dan sepasang sayap kecil di punggungku. Bagaimanapun juga, naga tetaplah naga.',
      'Aku melihat pantulanku pada genangan air di dekatku. Seekor naga muda yang tubuhnya tertutupi sisik perak... Penampilannya justru lebih mirip kadal bertanduk.',
      'Apa ini? Kadal yang agak imut? Rasanya seperti makhluk yang mungkin muncul dalam film dari perusahaan animasi tikus paling terkenal di dunia.',
      'Untungnya, meskipun masih sangat muda, aku tidak mengalami kesulitan saat menggerakkan tubuhku.',
      'Aku mengangkat tubuh dan melihat sekeliling tempat kelahiranku.',
      'Sebuah gua kecil yang kosong. Hanya ada genangan air di salah satu sudutnya. Tidak ada tanda-tanda keberadaan orang tua yang melahirkanku, bahkan suara serangga maupun burung pun tidak terdengar di tempat aneh ini.',
      'Ya. Dunia yang kuhadapi memang tempat yang sangat aneh.',
      'Bagaimana cara menjelaskannya, ya? Seolah-olah dunia ini belum selesai dibuat. Seperti sebuah hasil karya yang masih memiliki banyak kekurangan.',
      'Jika ditanya apa saja kekurangannya, mungkin ada banyak hal yang bisa kusebutkan. Namun, untuk permulaan, pepohonannya sangat kecil.',
      'Pohon terbesar bahkan tidak mencapai pinggangku. Seolah-olah semua pohon di sini hanyalah bibit yang baru saja ditanam.',
      'Selain itu, tidak ada suara serangga. Bahkan suara burung pun tidak terdengar.',
      'Sepertinya belum ada kehidupan sama sekali di sini.',
      'Apa dunia ini baik-baik saja...?',
    ],
  },
  {
    'judul': 'Bab 1 — Pertemuan dengan Sang Dewa (4)',
    'paragraf': [
      'Saat aku sedang memikirkan hal tersebut, sesuatu tiba-tiba muncul di sudut kanan bawah penglihatanku.',
      '✉️',
      'Bentuknya seperti sebuah amplop kecil. Apa ini? Seperti sebuah pesan...',
      'Dengan hati-hati, aku menyentuh amplop itu menggunakan jari-jariku yang tertutupi sisik. Tiba-tiba, amplop tersebut terbuka.',
      '┌────────────\nSepertinya kau berhasil bereinkarnasi dengan selamat!\nDunia itu belum lama terbentuk.\nJadi, kemungkinan besar belum ada makhluk hidup yang benar-benar berkembang di sana.\nTapi jangan khawatir!\nAku akan memberimu beberapa kemampuan sebagai bonus reinkarnasi.\nKemampuan pertama adalah kekuatan penciptaan.\nKau bisa menciptakan apa pun yang kau inginkan!\nDunia itu sendiri bisa kau anggap seperti mainanmu.\nAku akan menanamkan pengetahuan tentang cara menggunakan kemampuan ini ke dalam pikiranmu.\nPenuhilah dunia itu dengan kehidupan yang kau ciptakan sendiri!\nNamun, untuk menciptakan kehidupan, kau membutuhkan banyak pengetahuan.\nKarena itu, bonus kedua adalah kemampuan untuk mengakses informasi dari dunia lain.\nInternet, ya? Ada sesuatu yang luar biasa dari benda itu, lho.\nTentu saja, sebagai seseorang yang berasal dari dunia tersebut, kau pasti sudah mengenalnya dengan baik.\nKurasa kemampuan ini akan sangat membantumu.\nTerakhir, aku akan memberimu kemampuan untuk memanipulasi waktu.\nMeskipun umurmu tidak terbatas, menjalani kehidupan hari demi hari tanpa henti mungkin akan membuatmu kelelahan juga.\nMenghentikan waktu, mempercepatnya, atau memutarnya kembali bisa sedikit berisiko. Jadi, aku akan memberikan beberapa batasan dalam penggunaannya.\nDi dunia itu, kau bisa menjadi makhluk yang mahakuasa.\nOh, ngomong-ngomong, benda ini dibuat sebagai alat komunikasi untuk para dewa.\nNamanya GodTalk!\nUntuk sekarang, hanya kau dan aku yang menggunakannya.\nMungkin suatu hari nanti, jika ada dewa-dewa lain di dunia itu, mereka juga akan menggunakannya?\nJika memiliki pertanyaan, tanyakan saja melalui alat komunikasi ini.\nAku akan menjawabnya dengan senang hati.\n└────────────',
      'Apa-apaan ini.',
      'Pada saat itu, sesuatu yang sangat besar mulai mengalir masuk ke dalam pikiranku.',
      'Bonus pertama. Kekuatan seorang dewa. Kekuatan untuk menciptakan. Kekuatan untuk menciptakan kehidupan. Semua pengetahuan mengenai cara menggunakan kekuatan tersebut memenuhi pikiranku.',
      'Setelah itu, pengetahuan yang berkaitan dengan bonus kedua juga mengalir masuk ke dalam pikiranku. Tanpa ragu, aku langsung menggunakan kemampuan tersebut.',
      'Saat aku menggunakannya, sebuah jendela berbentuk persegi muncul di hadapanku. Bentuknya sangat familiar, seperti sebuah peramban web.',
      'Melihat tampilan mesin pencari paling terkenal dari dunia asalku, aku hanya bisa terdiam.',
      'Jadi... inilah bonus reinkarnasi...?',
    ],
  },
];
