# Nginx Proxy Manager bilan veb-serverlar va domenlarni boshqarish

Docker va Docker Compose yordamida Nginx Proxy Manager (NPM) o'rnatish va uning orqali bir nechta veb-xizmatni (sayt, ilova, admin panel) bitta serverda domen nomlari bilan boshqarishni o'rganish uchun BASIC darajadagi o'quv loyihasi.

## Loyiha tavsifi

NPM - reverse proxy'ni veb-interfeys orqali sozlash imkonini beradigan vosita. Brauzer so'rovi NPM'ga keladi, NPM esa so'rovdagi domen nomiga qarab uni kerakli ichki servisga yo'naltiradi. Let's Encrypt orqali bepul SSL sertifikat ham shu panelda olinadi.

Loyiha tarkibi:

| Servis | Image | Vazifasi |
|---|---|---|
| `proxy-manager` | `jc21/nginx-proxy-manager:2.17.1` | Reverse proxy va boshqaruv paneli |
| `website` | `nginx:alpine` | Test sayt |
| `application` | `nginx:alpine` | Test ilova |
| `admin-demo` | `nginx:alpine` | Test admin sahifa |

Asosiy xususiyatlar:

- Hamma servis `proxy-network` bridge tarmog'ida ishlaydi.
- Demo servislarning host portlari ochilmagan: ularga faqat NPM orqali kiriladi.
- NPM portlari: `80` (HTTP), `443` (HTTPS), `127.0.0.1:81` (admin panel, faqat localhost).
- Ma'lumotlar bazasi: NPM'ning standart SQLite bazasi (alohida DB servisi yo'q).
- Vaqt mintaqasi: `Asia/Tashkent`.
- Single-server sxema; SSL uchun Let's Encrypt.

Lokal sinov uchun `.test` domenlari ishlatiladi:

| Domen | Yo'naltiriladi |
|---|---|
| `web.example.test` | `website:80` |
| `app.example.test` | `application:80` |
| `admin.example.test` | `admin-demo:80` |

## Talablar

- Docker (Docker Desktop yoki Docker Engine) va Docker Compose v2 (`docker compose` buyrug'i).
- Bo'sh portlar: `80`, `443`, `81` (127.0.0.1 da).
- `scripts/*.sh` skriptlarini ishlatish uchun bash (Linux, macOS yoki Windows'da Git Bash/WSL).
- Domenlarni lokal sinash uchun `hosts` faylini tahrirlash huquqi (administrator/sudo).
- Haqiqiy domen va Let's Encrypt sertifikati kerak bo'lsa: domen DNS'i serveringizning ochiq IP manziliga yo'nalgan va 80/443 portlari internetdan ochiq bo'lishi shart. `.test` domenlariga Let's Encrypt sertifikat bermaydi.

Tekshirish:

```bash
docker --version
docker compose version
```

## O'rnatish

```bash
# 1. Loyiha papkasiga o'ting
cd olloyor

# 2. Muhit faylini yarating (ixtiyoriy: standart qiymat TZ=Asia/Tashkent)
cp .env.example .env

# 3. Konfiguratsiyani tekshiring
docker compose config
```

`.env` fayli Git'ga tushmaydi (`.gitignore`). Batafsil: [docs/installation.md](docs/installation.md).

## Ishga tushirish

Skript orqali:

```bash
./scripts/start.sh
```

Yoki to'g'ridan-to'g'ri:

```bash
docker compose up -d
docker compose ps
```

Birinchi ishga tushishda image'lar yuklab olinadi, NPM tayyor bo'lishi bir necha o'n soniya olishi mumkin.

### Lokal domenlarni sinash

`hosts` faylga qo'shing:

```
127.0.0.1  web.example.test app.example.test admin.example.test
```

- Linux/macOS: `/etc/hosts`
- Windows: `C:\Windows\System32\drivers\etc\hosts` (administrator sifatida)

Keyin NPM panelida har bir domen uchun Proxy Host yarating (Domain Names = domen, Forward Hostname = servis nomi, Forward Port = `80`). Qadamlar: [docs/configuration.md](docs/configuration.md).

Tekshirish:

```bash
curl -H "Host: web.example.test" http://127.0.0.1/
```

Yoki brauzerda `http://web.example.test`.

## Boshqaruv paneliga kirish

1. Brauzerda oching: <http://127.0.0.1:81>
2. NPM 2.x birinchi ishga tushganda admin akkauntni o'zi so'raydi/yaratadi. Birinchi kirishda admin akkauntni kuchli parol bilan yarating (yoki almashtiring).
3. Panelga faqat shu kompyuterning o'zidan (localhost) kirish mumkin: `81` port tashqi tarmoqqa ochilmagan.

Masofadagi serverda panelga SSH tunnel orqali kiring:

```bash
ssh -L 8181:127.0.0.1:81 foydalanuvchi@server-ip
# keyin brauzerda: http://127.0.0.1:8181
```

## Fayl tuzilmasi

```
olloyor/
├── docker-compose.yml        # Barcha servislar, tarmoq va volumelar
├── .env.example              # Muhit o'zgaruvchilari namunasi (TZ)
├── .gitignore                # .env, backups/, kalitlar Git'ga tushmaydi
├── sites/
│   ├── website/index.html    # website servisi uchun demo sahifa
│   ├── application/index.html
│   └── admin-demo/index.html
├── scripts/
│   ├── start.sh
│   ├── stop.sh
│   ├── restart.sh
│   ├── status.sh
│   └── backup.sh
├── docs/
│   ├── architecture.md
│   ├── installation.md
│   ├── configuration.md
│   └── testing.md
└── backups/                  # Zaxira nusxalar (gitignore'da)
```

Volumelar: `npm_data` (`/data`: SQLite baza, NPM sozlamalari) va `npm_letsencrypt` (`/etc/letsencrypt`: sertifikatlar). Demo HTML fayllar `./sites/<nom>/` dan konteynerga read-only ulanadi.

## Skriptlar

| Skript | Vazifasi |
|---|---|
| `./scripts/start.sh` | Servislarni ishga tushiradi |
| `./scripts/stop.sh` | Servislarni to'xtatadi (volumelarni o'chirmaydi) |
| `./scripts/restart.sh` | Servislarni qayta ishga tushiradi |
| `./scripts/status.sh` | Servislar holatini ko'rsatadi |
| `./scripts/backup.sh` | `npm_data` va `npm_letsencrypt` zaxirasini oladi; izchillik uchun NPM'ni vaqtincha to'xtatadi |

Zaxira nusxalar `backups/` papkasiga tushadi. Agar skriptlar ishga tushmasa: `chmod +x scripts/*.sh`.

## Xavfsizlik

- Admin panel (`81`) faqat `127.0.0.1` ga bog'langan; uni `0.0.0.0` ga ochmang.
- Birinchi kirishda kuchli, noyob parol bilan admin akkaunt yarating.
- Demo servislarning portlari host'ga ochilmagan: ularga faqat NPM orqali kiriladi.
- Demo HTML fayllar konteynerga `:ro` (faqat o'qish) rejimida ulangan.
- `npm_letsencrypt` volumeni va `backups/` ni maxfiy saqlang (sertifikat kalitlari va baza bor); ular Git'ga tushmasligi kerak.
- Image versiyasi qotirilgan (`2.17.1`): yangilashdan oldin zaxira oling.
- Haqiqiy domenlarda HTTPS (Let's Encrypt) va "Force SSL" yoqing.
- `docker compose down -v` buyrug'i volumelarni, ya'ni barcha NPM sozlamalari va sertifikatlarni o'chiradi. Ehtiyot bo'ling.

Batafsil: [docs/architecture.md](docs/architecture.md#xavfsizlik-qarorlari).

## Muammolarni bartaraf qilish

### Port band (80, 443 yoki 81)

Xato: `bind: address already in use` yoki `port is already allocated`. Portni nima band qilganini toping.

Linux/macOS:

```bash
sudo ss -ltnp | grep -E ':(80|443|81)\s'
```

Windows (PowerShell):

```powershell
netstat -ano | findstr ":80 :443 :81"
```

Band qilgan dasturni (masalan, boshqa nginx, Apache, IIS) to'xtating va qayta ishga tushiring.

### Docker daemon ishlamayapti

Xato: `Cannot connect to the Docker daemon` yoki `error during connect`.

- Windows/macOS: Docker Desktop'ni ishga tushiring va to'liq yuklanishini kuting.
- Linux: `sudo systemctl start docker`
- Tekshirish: `docker info`

### Domen ochilmayapti (hosts)

- `hosts` faylida uchala domen borligini va xato yozilmaganini tekshiring.
- Brauzer keshi yoki DNS keshini tozalang (Windows: `ipconfig /flushdns`).
- NPM panelida Proxy Host yaratilganini va statusi "Online" ekanini tekshiring.
- `curl -H "Host: web.example.test" http://127.0.0.1/` ishlasa, muammo `hosts` faylda.

### 502 Bad Gateway

NPM servisga ulana olmayapti.

- Servis ishlayaptimi: `docker compose ps`
- Proxy Host sozlamasida Forward Hostname servis nomiga (`website`, `application`, `admin-demo`) mos va port `80` ekanini tekshiring. `localhost` yozmang: NPM konteyneri ichida u NPM'ning o'zini bildiradi.
- Sxema `http` ekanini tekshiring.
- Loglar: `docker compose logs website` va `docker compose logs proxy-manager`.

### Panel ochilmayapti (127.0.0.1:81)

- Konteyner holati: `docker compose ps proxy-manager`
- Loglar: `docker compose logs -f proxy-manager` (birinchi ishga tushishda tayyor bo'lishi uchun biroz kuting).
- Panelga faqat shu mashinadan `http://127.0.0.1:81` orqali kiriladi; boshqa kompyuterdan yoki server IP orqali ochilmaydi (SSH tunnel ishlating).
- `81` port boshqa dastur bilan band emasligini tekshiring.

## Hujjatlar

- [docs/architecture.md](docs/architecture.md) - tizim arxitekturasi
- [docs/installation.md](docs/installation.md) - o'rnatish
- [docs/configuration.md](docs/configuration.md) - sozlash (Proxy Host, SSL)
- [docs/testing.md](docs/testing.md) - sinash
