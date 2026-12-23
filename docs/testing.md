# Sinovlar

Quyidagi 8 ta ssenariy loyiha to'g'ri ishlayotganini tekshiradi. Buyruqlarni loyiha ildiz papkasida bajaring.

## Sinov ssenariylari

| # | Sinov | Buyruq | Kutiladigan natija |
|---|---|---|---|
| 1 | Compose faylini tekshirish | `docker compose config -q` | Hech qanday chiqish va xato yo'q (exit code 0) |
| 2 | Servislarni ishga tushirish | `docker compose up -d` so'ng `docker compose ps` | `proxy-manager`, `website`, `application`, `admin-demo` hammasi `running` |
| 3 | Admin panel ochilishi | `curl -I http://127.0.0.1:81` | HTTP javob keladi (masalan, `200`); brauzerda <http://127.0.0.1:81> ochiladi |
| 4 | Demo servislar Docker tarmog'ida | `docker exec proxy-manager curl -s http://website` (shuningdek `http://application`, `http://admin-demo`) | Har bir servisning HTML sahifasi chiqadi |
| 5 | Proxy Host yo'riqnomasi | `docs/configuration.md` (b) bo'limini bajaring, so'ng brauzerda `http://web.example.test`, `http://app.example.test`, `http://admin.example.test` ni oching | Har bir domen o'z demo sahifasini ko'rsatadi |
| 6 | `hosts` faylisiz tekshirish | `curl -H "Host: web.example.test" http://127.0.0.1/` (shuningdek `app.example.test`, `admin.example.test`) | Mos demo sahifaning HTML'i qaytadi |
| 7 | Sozlamalar saqlanishi (volume) | `docker compose restart` yoki `docker compose down` so'ng `docker compose up -d` | NPM'da Proxy Host'lar va foydalanuvchi saqlanib qoladi |
| 8 | Zaxira nusxa | `./scripts/backup.sh` so'ng `tar tzf backups/<fayl-nomi>.tar.gz` | `backups/` da `tar.gz` fayl paydo bo'ladi, `tar tzf` mazmunini xatosiz ko'rsatadi |

## Izohlar

**4-sinov.** Agar `curl` ishlamasa (masalan, "not found"), muqobilini sinang:

```bash
docker exec proxy-manager wget -qO- http://website
```

Birinchisi ishlamasa, ikkinchisini sinang. Shu tarzda `application` va `admin-demo` ni ham tekshiring.

**5 va 6-sinov.** Proxy Host'lar yaratilmagan bo'lsa, NPM standart sahifa yoki xato qaytaradi. Avval `docs/configuration.md` dagi (b) qadamlarini bajaring. 5-sinov uchun `hosts` fayli ham kerak ((a) bo'limi).

**7-sinov.** Ma'lumotlar `npm_data` va `npm_letsencrypt` volumelarida saqlanadi. `docker compose down` volumelarni o'chirmaydi (`-v` flagini **ishlatmang**).

**8-sinov.** `backup.sh` NPM'ni vaqtincha to'xtatadi, shuning uchun bu vaqtda proxy ishlamaydi. Skript tugagach NPM qayta ishga tushganini `docker compose ps` bilan tekshiring.

**Let's Encrypt sinovi.** Real domen va DNS kerak: bajarilmadi. Shartlar `docs/configuration.md` ning (c) bo'limida.

## Sinov natijalari

| # | Sinov | Holat |
|---|---|---|
Sinov sanasi: 2026-12-22, Windows 11 + Docker Desktop (Docker 29.10.2, Compose v5.8.1).

| # | Sinov | Holat | Izoh |
|---|---|---|---|
| 1 | `docker compose config -q` | O'tdi | Xatosiz |
| 2 | `docker compose up -d` va `ps` | O'tdi | 4 konteyner ishlayapti; NPM `80`, `443`, `127.0.0.1:81` da |
| 3 | Admin panel (`127.0.0.1:81`) | O'tdi | HTTP 200; LAN IP orqali `:81` ga ulanib bo'lmadi (to'g'ri) |
| 4 | Demo servislar Docker tarmog'ida | O'tdi | `proxy-manager` ichidan uchala servis sahifasi o'qildi; demo servislarda host port yo'q |
| 5 | Proxy Host yo'riqnomasi | **Qo'lda bajariladi** | NPM akkaunti brauzerda yaratilishi kerak; `configuration.md` bo'yicha bajaring |
| 6 | `Host:` sarlavhasi bilan tekshirish | **Qo'lda bajariladi** | 5-sinovdan keyin bajariladi (Proxy Host kerak) |
| 7 | Restart/down-up dan keyin saqlanish | O'tdi | `scripts/restart.sh` (down + up) dan keyin `/data` dagi test fayl saqlanib qoldi |
| 8 | `backup.sh` va `tar tzf` | O'tdi | Arxivda `data/` (shu jumladan `database.sqlite`) bor; NPM zaxiradan keyin qayta ishga tushdi |
| - | Let's Encrypt | Bajarilmadi | Real domen va DNS kerak (shartlar `configuration.md` da) |

Eslatma: Windows fayl tizimida `backup.sh` dagi `chmod 600` ta'sir qilmaydi; Linux serverda ishlaydi.
