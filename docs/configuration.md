# Sozlash

Bu hujjatda lokal domenlar, NPM'da Proxy Host yaratish, SSL (Let's Encrypt) va xavfsizlik sozlamalari berilgan.

Loyiha servislari: `proxy-manager` (NPM), `website`, `application`, `admin-demo`. Hammasi `proxy-network` tarmog'ida. Demo servislarning host portlari yo'q, ularga faqat NPM orqali kiriladi.

## (a) Lokal domenlar

Lokal sinov uchun domenlarni kompyuteringizdagi `hosts` fayliga yozing. `.test` domenlari aynan lokal sinov uchun mo'ljallangan va internetda haqiqiy emas.

Qo'shiladigan qator:

```
127.0.0.1 web.example.test app.example.test admin.example.test
```

**Windows**: faylni administrator huquqi bilan tahrirlang (masalan, Notepad'ni "Run as administrator" bilan oching):

```
C:\Windows\System32\drivers\etc\hosts
```

**Linux**:

```bash
sudo nano /etc/hosts
```

Saqlagandan keyin brauzerda `http://web.example.test` ochilishi kerak (Proxy Host yaratilgandan keyin, (b) bo'limiga qarang).

## (b) NPM'da 3 ta Proxy Host yaratish

1. <http://127.0.0.1:81> ga kiring.
2. **Hosts -> Proxy Hosts -> Add Proxy Host** ni bosing.
3. Har bir domen uchun quyidagi qiymatlarni kiriting:

| Domain Names | Scheme | Forward Hostname / IP | Forward Port |
|---|---|---|---|
| `web.example.test` | http | `website` | 80 |
| `app.example.test` | http | `application` | 80 |
| `admin.example.test` | http | `admin-demo` | 80 |

4. **Block Common Exploits** ni yoqing. **Websockets Support** ixtiyoriy (demo sahifalar uchun shart emas).
5. **Save** ni bosing. Holat `Online` bo'lishi kerak.

`website`, `application`, `admin-demo` nomlari Docker tarmog'ida konteyner nomi bo'yicha hal qilinadi, shuning uchun IP kerak emas.

## (c) SSL (Let's Encrypt)

> **OGOHLANTIRISH**
> - `.test` domenlariga Let's Encrypt sertifikati **berilmaydi**. Sertifikat faqat internetda haqiqiy va ochiq tekshiriladigan domenga beriladi.
> - Haqiqiy domen bo'lmasa, loyiha **lokal HTTP rejimida** sinaladi (`http://web.example.test`). Bu holda SSL "muvaffaqiyatli" ishlayotgandek ko'rsatilmaydi va ko'rsatilishi ham mumkin emas.
> - Admin panelni (port 81) internetga **ochmang**. U faqat `127.0.0.1` da ishlashi kerak.

### Talablar

- Haqiqiy domen (masalan, o'zingizga tegishli domen).
- Domenning DNS A yozuvi serveringizning tashqi IP manzilini ko'rsatishi kerak.
- 80 va 443 portlari internetdan ochiq bo'lishi kerak (server firewall'i va router/port forwarding).

### Qadamlar

1. **DNS**: domen provayderingizda har bir subdomen uchun A yozuvi yarating. Qiymat sifatida serveringizning tashqi IP manzilini kiriting: `<o'zingizning tashqi IP manzilingiz>`.
2. **Portlar**: 80 va 443 ni firewall va routerda oching. Let's Encrypt tekshiruvi 80-port orqali o'tadi.
3. DNS yangilanganini tekshiring (tarqalishi biroz vaqt olishi mumkin):
   ```bash
   nslookup web.sizning-domeningiz.uz
   ```
4. NPM'da Proxy Host yarating yoki mavjudini tahrirlang, **Domain Names** ga haqiqiy domenni yozing.
5. **SSL** tabini oching. **SSL Certificate** ro'yxatidan **Request a new SSL Certificate** ni tanlang.
6. **Email Address for Let's Encrypt** maydoniga o'zingizning email manzilingizni kiriting.
7. **I Agree to the Let's Encrypt Terms of Service** ni belgilang (shartlar: <https://letsencrypt.org/repository/>).
8. **Force SSL** va **HTTP/2 Support** ni yoqing, so'ng **Save** ni bosing.
9. HTTPS orqali tekshiring:
   ```bash
   curl -I https://web.sizning-domeningiz.uz
   ```
   Javob `HTTP/2 200` (yoki `HTTP/1.1 200`) bo'lishi kerak.

### Yangilash

NPM sertifikatlarni avtomatik yangilaydi. Let's Encrypt sertifikati taxminan 90 kun amal qiladi. Holatni va muddatni NPM'da **SSL Certificates** sahifasida ko'rishingiz mumkin. Yangilash ishlashi uchun 80-port ochiq va DNS to'g'ri bo'lib turishi shart.

## (d) Xavfsizlik

- NPM'ga birinchi marta kirganda ko'rsatilgan yo'riqqa amal qiling va **standart yoki vaqtinchalik ma'lumotlarni darhol almashtiring** (email va parol).
- Kuchli parol ishlating: kamida 12 belgi, harf, raqam va belgilar aralashmasi, boshqa joyda ishlatilmagan.
- Admin panel (81-port) faqat `127.0.0.1` ga bog'langan. `docker-compose.yml` dagi `127.0.0.1:81:81` ni `81:81` ga o'zgartirmang.
- Zaxira nusxalarni (`backups/`) himoyalangan joyda saqlang: ularda NPM sozlamalari va sertifikatlar bor.
