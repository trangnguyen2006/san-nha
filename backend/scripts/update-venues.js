require("dotenv").config();
const { db } = require("../firebase");

const VENUES = {
  v909: {
    name: "CLB Cầu Lông Trường Chinh 909",
    sport: "cl",
    street: "909/6 Trường Chinh",
    ward: "Phường Tây Thạnh",
    phone: "0944 834 486",
    lat: 10.820627,
    lng: 106.6278254,
  },
  pam: {
    name: "PAM Badminton",
    sport: "cl",
    street: "1/42 Nguyễn Văn Quá",
    ward: "Phường Đông Hưng Thuận",
    phone: "0388 319 238",
    lat: 10.8269795,
    lng: 106.6266969,
  },
  chaolua: {
    name: "Sân bóng Chảo Lửa",
    sport: "bd",
    street: "38 Phan Thúc Duyện",
    ward: "Phường Tân Sơn Nhất",
    phone: "0777 700 000",
    lat: 10.8062194,
    lng: 106.6555175,
  },
  sky: {
    name: "Swin Pickleball Quận 10",
    sport: "pb",
    street: "218A Thành Thái",
    ward: "Phường Hòa Hưng",
    phone: "0938 344 218",
    lat: 10.7779688,
    lng: 106.6620697,
  },
  pbtt: {
    name: "PK Pickleball Tân Phú",
    sport: "pb",
    street: "222 Thoại Ngọc Hầu",
    ward: "Phường Phú Thạnh",
    phone: "0707 681 222",
    lat: 10.7786552,
    lng: 106.6304234,
  },
  pbbhh: {
    name: "Sân Pickleball Thủy Tiên Bình Tân",
    sport: "pb",
    street: "Đường Lê Đức Anh",
    ward: "Phường Bình Tân",
    phone: "0908 780 391",
    lat: 10.7836273,
    lng: 106.5935067,
  },
  cltsn: {
    name: "CLB Cầu Lông Tân Phúc",
    sport: "cl",
    street: "36/48 Huỳnh Thiện Lộc",
    ward: "Phường Tân Phú",
    phone: "0903 938 919",
    lat: 10.7787125,
    lng: 106.6362366,
  },
  clpth: {
    name: "Sân Cầu Lông T19",
    sport: "cl",
    street: "43/4 Thành Thái",
    ward: "Phường Diên Hồng",
    phone: "0947 268 168",
    lat: 10.771316,
    lng: 106.664713,
  },
  tnpt: {
    name: "Sân Tennis Thanh Lam",
    sport: "tn",
    street: "262/32 Lũy Bán Bích",
    ward: "Phường Tân Phú",
    phone: "0908 486 291",
    lat: 10.7721851,
    lng: 106.6349718,
  },
  tntp: {
    name: "Sân Tennis TDTT Công An TP.HCM",
    sport: "tn",
    street: "Đối diện 313 Khuông Việt",
    ward: "Phường Tân Phú",
    phone: "0936 667 311",
    lat: 10.770532,
    lng: 106.637411,
  },
  tnbhh: {
    name: "Sân Tennis Văn Gia",
    sport: "tn",
    street: "354/47/72 Quốc lộ 1A",
    ward: "Phường Bình Tân",
    phone: "0906 646 869",
    lat: 10.807523,
    lng: 106.5973227,
  },
  bdbtd: {
    name: "Sân bóng cỏ nhân tạo Sông Quê",
    sport: "bd",
    street: "298/55 Tân Hòa Đông",
    ward: "Phường Bình Trị Đông",
    phone: "0908 388 277",
    lat: 10.7642222,
    lng: 106.620457,
  },
};

// Xóa 2 sân thêm thử trước đó (nếu đã lỡ chạy bản script cũ). Không có thì bỏ qua.
const REMOVE = ["clt19", "pbswin"];

// Ảnh sân: đặt file vào backend/public/images/venues/ rồi ghi tên file ở đây.
// Ví dụ: v909: ['v909-1.jpg', 'v909-2.jpg'],  -> link: <BASE>/images/venues/v909-1.jpg
const IMAGE_BASE = "https://san-nha-red.vercel.app/images/venues/";
const IMAGES = {
  // v909: ['v909-1.jpg'],
};

(async () => {
  const batch = db.batch();
  for (const [id, data] of Object.entries(VENUES)) {
    const update = { ...data };
    if (IMAGES[id]) update.images = IMAGES[id].map((f) => IMAGE_BASE + f);
    batch.update(db.collection("venues").doc(id), update);
  }
  for (const id of REMOVE) batch.delete(db.collection("venues").doc(id));
  await batch.commit();
  console.log(`Đã cập nhật ${Object.keys(VENUES).length} sân.`);
  process.exit(0);
})().catch((e) => {
  console.error("Lỗi:", e.message);
  process.exit(1);
});
