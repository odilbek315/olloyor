# Tizim arxitekturasi

Bu hujjat loyihaning tuzilishi, servislar o'zaro qanday bog'langani va qaror sabablarini tushuntiradi. Ishga tushirish bo'yicha: [../README.md](../README.md).

## Maqsad va doira

- Maqsad: bitta serverda bir nechta veb-servisni domen nomlari bilan NPM orqali boshqarish.
- Daraja: BASIC. Single-server, Docker + Docker Compose, NPM'ning standart SQLite bazasi.
- Doiradan tashqari: yuqori mavjudlik (HA), bir nechta server, tashqi DB, monitoring.

## Umumiy sxema

```mermaid
flowchart LR
    B[Brauzer] -->|HTTP 80 / HTTPS 443| NPM
    ADM[Administrator] -->|127.0.0.1:81 faqat localhost| NPM

    subgraph HOST[Docker host]
        subgraph NET[proxy-network - bridge]
            NPM[proxy-manager<br/>Nginx Proxy Manager 2.17.1]
            W[website:80<br/>nginx:alpine]
            A[application:80<br/>nginx:alpine]
            D[admin-demo:80<br/>nginx:alpine]
        end
        V1[(npm_data<br/>/data)]
        V2[(npm_letsencrypt<br/>/etc/letsencrypt)]
    end

    NPM -->|web.example.test| W
    NPM -->|app.example.test| A
    NPM -->|admin.example.test| D
    NPM --- V1
    NPM --- V2
```

Muhim: faqat `proxy-manager` host portlarini ochadi (`80`, `443`, `127.0.0.1:81`). `website`, `application`, `admin-demo` uchun `ports:` berilmagan, ya'ni ularga tashqaridan to'g'ridan-to'g'ri kirib bo'lmaydi.

## Komponentlar

| Komponent | Image | Host portlari | Ma'lumot |
|---|---|---|---|
| `proxy-manager` | `jc21/nginx-proxy-manager:2.17.1` | `80`, `443`, `127.0.0.1:81` | `npm_data`, `npm_letsencrypt` |
| `website` | `nginx:alpine` | yo'q | `./sites/website` (ro) |
| `application` | `nginx:alpine` | yo'q | `./sites/application` (ro) |
| `admin-demo` | `nginx:alpine` | yo'q | `./sites/admin-demo` (ro) |

Hamma servisda `TZ=Asia/Tashkent` (`.env` orqali o'zgartirish mumkin) va `restart: unless-stopped`.

## Docker network ishlashi

`docker-compose.yml` da `proxy-network` nomli bridge tarmog'i e'lon qilingan va barcha servislar unga ulangan. Docker bunday (user-defined) tarmoqda o'rnatilgan DNS serverni beradi: har bir servis o'z nomi (va konteyner nomi) bilan topiladi.

Shu sabab NPM'da Proxy Host sozlanayotganda IP manzil emas, servis nomi yoziladi:

| Forward Hostname | Forward Port |
|---|---|
| `website` | `80` |
| `application` | `80` |
| `admin-demo` | `80` |

Natijalar:

- Konteyner IP manzili qayta ishga tushganda o'zgarsa ham, nom bo'yicha ulanish buzilmaydi.
- Port `80` - bu konteyner ichidagi port. U host'da ochilmagan va ochilishi shart emas.
- `localhost` yozish xato: NPM konteyneri ichida u NPM'ning o'zi. Natija - `502 Bad Gateway`.
- Tarmoq nomi `name: proxy-network` bilan qotirilgan, shuning uchun loyiha prefiksi qo'shilmaydi.

## Reverse proxy mexanizmi

NPM ichida Nginx ishlaydi. Bitta IP va port (`80`/`443`) ustida bir nechta domen xizmat qilishi HTTP `Host` sarlavhasi tufayli mumkin:

1. Brauzer `web.example.test` ni hosts/DNS orqali server IP'ga aylantiradi va `Host: web.example.test` sarlavhasi bilan so'rov yuboradi.
2. NPM'dagi Nginx `server_name` bo'yicha mos Proxy Host'ni tanlaydi.
3. So'rov shu Proxy Host'ga sozlangan manzilga (`http://website:80`) uzatiladi.
4. Javob teskari yo'l bilan brauzerga qaytadi.

```mermaid
sequenceDiagram
    participant B as Brauzer
    participant N as NPM (Nginx)
    participant W as website:80
    B->>N: GET / (Host: web.example.test)
    N->>N: Host bo'yicha Proxy Host'ni tanlash
    N->>W: GET / (proxy-network ichida)
    W-->>N: 200 OK (index.html)
    N-->>B: 200 OK
```

Mos Proxy Host topilmasa, NPM o'zining standart sahifasini/xatosini qaytaradi. HTTPS yoqilganda TLS NPM'da tugaydi (SSL termination); NPM va servislar orasidagi aloqa ichki tarmoqda oddiy HTTP.

Domenlar xaritasi:

| Domen | Maqsad |
|---|---|
| `web.example.test` | `website:80` |
| `app.example.test` | `application:80` |
| `admin.example.test` | `admin-demo:80` |

`.test` zonasi lokal sinov uchun ajratilgan; domenlar `hosts` faylida `127.0.0.1` ga yo'naltiriladi. Let's Encrypt faqat haqiqiy, ochiq domenlarga sertifikat beradi.

## Ma'lumotlar saqlanishi

| Joy | Konteynerdagi yo'l | Mazmuni |
|---|---|---|
| Volume `npm_data` | `/data` | NPM SQLite bazasi (foydalanuvchilar, Proxy Host'lar), Nginx konfiguratsiyalari, loglar |
| Volume `npm_letsencrypt` | `/etc/letsencrypt` | Let's Encrypt akkaunti va sertifikatlari |
| `./sites/<nom>/` (read-only) | `/usr/share/nginx/html` | Demo HTML (`index.html`) |

- Volumelar nomlangan (`name:` bilan qotirilgan), konteyner o'chirilsa ham saqlanadi.
- `./scripts/stop.sh` volumelarni o'chirmaydi. `docker compose down -v` esa o'chiradi.
- Zaxira: `./scripts/backup.sh` NPM'ni vaqtincha to'xtatib volumelarni `backups/` ga nusxalaydi. SQLite fayli yozilayotgan paytda nusxalanmasligi uchun to'xtatish kerak. `backups/` Git'ga tushmaydi.

## Xavfsizlik qarorlari

| Qaror | Sabab |
|---|---|
| Admin panel `127.0.0.1:81` ga bog'langan | Boshqaruv interfeysi internetga ochiq bo'lmasligi uchun; masofadan SSH tunnel orqali kiriladi |
| Demo servislarda `ports:` yo'q | Himoya va yagona kirish nuqtasi: trafik faqat NPM orqali o'tadi |
| Demo HTML `:ro` ulangan | Konteyner buzilsa ham sayt fayllari o'zgartirilmaydi |
| Image versiyasi qotirilgan (`2.17.1`, `latest` emas) | Kutilmagan yangilanishlarning oldini olish; yangilash ongli va zaxiradan keyin |
| Parol/maxfiy ma'lumot repoda yo'q | `.env`, `*.pem`, `*.key`, `backups/` `.gitignore` da; admin akkaunt birinchi kirishda kuchli parol bilan yaratiladi |
| Let's Encrypt (haqiqiy domenlarda) | Bepul, avtomatik yangilanadigan TLS sertifikat |
| Alohida DB servisi yo'q (SQLite) | BASIC daraja uchun soddalik; kamchilik: faqat bitta NPM nusxasi, HA yo'q |

Ma'lum cheklovlar: single-server (server ishdan chiqsa, hammasi to'xtaydi), `80`/`443` portlari ochiq bo'lgani uchun host firewall'ini sozlash kerak.

## Bog'liq hujjatlar

- [../README.md](../README.md)
- [installation.md](installation.md)
- [configuration.md](configuration.md)
- [testing.md](testing.md)
