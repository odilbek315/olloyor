# O'rnatish

Bu hujjat loyihani noldan ishga tushirishgacha bo'lgan qadamlarni tushuntiradi. Loyiha Docker va Docker Compose asosida ishlaydi (bitta server, NPM `jc21/nginx-proxy-manager:2.17.1`, SQLite).

## 1. Docker o'rnatish

### Windows (Docker Desktop)

1. Rasmiy yo'riqnomani oching: <https://docs.docker.com/desktop/setup/install/windows-install/>
2. Tizim talablarini (WSL 2 yoki Hyper-V) tekshiring va Docker Desktop'ni o'rnating.
3. O'rnatgandan keyin Docker Desktop'ni ishga tushiring va u to'liq yuklanishini kuting.

### Linux (Docker Engine + Compose plugin)

1. Docker Engine: <https://docs.docker.com/engine/install/> (o'z distributivingizni tanlang).
2. Docker Compose plugin: <https://docs.docker.com/compose/install/linux/>
3. Ixtiyoriy: `sudo` siz ishlatish uchun foydalanuvchini `docker` guruhiga qo'shish bo'yicha rasmiy "post-installation" yo'riqnomasiga qarang.

## 2. Docker va Compose'ni tekshirish

```bash
docker --version
docker compose version
```

Ikkala buyruq ham versiya raqamini chiqarishi kerak. Xato chiqsa, Docker Desktop (yoki Docker xizmati) ishlayotganini tekshiring.

## 3. Loyihani tayyorlash

Loyiha papkasiga o'ting va `.env` faylini yarating:

```bash
cp .env.example .env
```

Windows PowerShell'da:

```powershell
Copy-Item .env.example .env
```

`.env` faylida vaqt mintaqasi (`TZ`) belgilanadi. Qiymat berilmasa, `docker-compose.yml` ichidagi standart qiymat `Asia/Tashkent` ishlatiladi.

Compose faylini tekshiring (xato bo'lmasa, hech narsa chiqmaydi):

```bash
docker compose config -q
```

## 4. Ishga tushirish

```bash
./scripts/start.sh
```

Yoki to'g'ridan-to'g'ri:

```bash
docker compose up -d
docker compose ps
```

Barcha to'rt servis (`proxy-manager`, `website`, `application`, `admin-demo`) `running` holatida bo'lishi kerak.

> Windows'da `.sh` skriptlarni Git Bash yoki WSL orqali ishga tushiring. Bo'lmasa, yuqoridagi `docker compose` buyruqlarini ishlating.

## 5. Admin panelni ochish

Brauzerda: <http://127.0.0.1:81>

Panel faqat lokal kompyuterdan (`127.0.0.1`) ochiladi. NPM'ning o'zi 80 va 443 portlarida ishlaydi. Birinchi kirish va xavfsizlik sozlamalari `docs/configuration.md` da.

## 6. Boshqaruv skriptlari

| Skript | Vazifa |
|---|---|
| `./scripts/start.sh` | Servislarni ishga tushiradi |
| `./scripts/stop.sh` | Servislarni to'xtatadi (volumelarni o'chirmaydi) |
| `./scripts/restart.sh` | Servislarni qayta ishga tushiradi |
| `./scripts/status.sh` | Holatni ko'rsatadi |
| `./scripts/backup.sh` | `backups/` papkasiga `tar.gz` zaxira nusxa oladi (NPM vaqtincha to'xtatiladi) |

## Keyingi qadamlar

- Domenlar va Proxy Host sozlash: `docs/configuration.md`
- Tekshirish ssenariylari: `docs/testing.md`
