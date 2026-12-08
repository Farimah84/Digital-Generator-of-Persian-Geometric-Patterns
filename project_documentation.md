# مستندات پروژه: ترسیم ستاره 12پر با VHDL

**نسخه فعلی: 2**

| نسخه | توضیح | بخش‌ها |
|---|---|---|
| 1 | طراحی رفتاری (Behavioral) با یک process، Testbench و تولید `star12.pgm` | 1 تا 8 |
| 2 | تقسیم به بلوک‌های ساختاری (`star_geometry` و `star_color`) و اتصال با Port Map در `starShape` | 9 |

## 1. معرفی پروژه

این پروژه مداری با زبان VHDL توصیف می‌کند که برای هر پیکسل تصویر تشخیص می‌دهد **داخل یک ستاره 12پر است یا بیرون آن**.

- **ورودی مدار:** مختصات یک پیکسل (`pixel_x`, `pixel_y`) و مختصات مرکز ستاره (`center_x`, `center_y`)، همراه با سیگنال‌های کنترلی `clk`، `reset` و `enable`.
- **خروجی مدار:** سیگنال `pattern_on` (مقدار `'1'` یعنی پیکسل داخل ستاره است) و رنگ 12بیتی `rgb_out` (طلایی برای داخل ستاره و پس‌زمینه برای خارج از آن یا حالت غیرفعال).
- **نتیجه نهایی:** یک Testbench (`starShape_TB`) پیکسل‌های یک ناحیه 201×201 را به‌ترتیب به مدار می‌دهد و خروجی را در فایل تصویری `star12.pgm` ذخیره می‌کند.

> **نکته مهم:** این طراحی برای **شبیه‌سازی** نوشته شده است، نه برای پیاده‌سازی مستقیم روی FPGA. دلیل آن در بخش «محدودیت‌ها» توضیح داده شده است.

## 2. مشخصات پروژه

| مورد | مقدار |
|---|---|
| نام Workspace | `twelve_pointed_star` |
| نام Entity طراحی | `starShape` |
| نام Architecture | `Structural` (شامل زیربلوک‌های `Behavioral` برای `star_geometry` و `star_color`) |
| نام Testbench | `starShape_TB` (نام Architecture: `Testbench`) |
| دوره کلاک | `10 ns` (فرکانس 100 مگاهرتز) |
| مرکز ستاره | `(320, 240)` |
| ناحیه تصویر‌برداری | `x` از `220` تا `420` و `y` از `140` تا `340`، یعنی `201×201` پیکسل |
| فایل خروجی | `star12.pgm` |
| زمان شبیه‌سازی | `500 us` (کافی برای پردازش `40,401` پیکسل با سیکل `10 ns` که حدود `404 us` زمان می‌برد) |

## 3. مسیر پروژه (از ایده تا نتیجه)

1. **تعریف مسئله:** مدار باید تشخیص دهد هر پیکسل داخل ستاره 12پر قرار دارد یا خیر.
2. **استخراج فرمول هندسی:** ستاره با فاصله و زاویه پیکسل نسبت به مرکز توصیف می‌شود (بخش 4).
3. **طراحی مدار `starShape`:** تشخیص هندسی در `star_geometry` و تولید خروجی/رنگ در `star_color` انجام و در `starShape` به هم متصل می‌شوند (بخش 5 و بخش 9).
4. **نوشتن Testbench (`starShape_TB`):** کلاک می‌سازد، پیکسل‌ها را وارد می‌کند و خروجی را در `star12.pgm` می‌نویسد (بخش 6).
5. **اجرای شبیه‌سازی به مدت 500 میکروثانیه:** فایل `star12.pgm` تولید می‌شود و Waveform بررسی می‌شود (بخش 7).
6. **بررسی نتیجه:** فایل PGM به PNG تبدیل و شکل ستاره بررسی می‌شود.

### 3.1 مرجع هندسی: رأس‌های ستاره

نقش اصلی از کاشی‌کاری هندسی ایرانی الهام گرفته شده است. تصاویر مرجع پروژه یک کاشی ستاره 12پر تیموری (ایران، 1444 میلادی) با مراحل ساخت هندسی آن از دایره‌های متقاطع و بازسازی یک نقش الحمراء با همان روش گام‌به‌گام هستند.

![نمونه مرجع 1](images/sample1.jpg)

![نمونه مرجع 2](images/sample2.png)

در تحلیل اولیه، ستاره با 24 رأس توصیف شد: 12 رأس بیرونی روی شعاع $R_{out}$ با گام $30^\circ$، و 12 رأس درونی روی شعاع $R_{in}$ با $15^\circ$ انحراف:

$$X_{out}(k) = X_c + R_{out} \cdot \cos(k \cdot 30^\circ), \quad Y_{out}(k) = Y_c + R_{out} \cdot \sin(k \cdot 30^\circ)$$

$$X_{in}(k)  = X_c + R_{in}  \cdot \cos(k \cdot 30^\circ + 15^\circ), \quad Y_{in}(k) = Y_c + R_{in} \cdot \sin(k \cdot 30^\circ + 15^\circ)$$

$$k = 0, 1, \dots, 11$$

این همان ساختار «نوک و فرورفتگی» بخش 4 است: نوک‌ها روی مضرب‌های $30^\circ$ و فرورفتگی‌ها روی $15^\circ$ بعد از آن‌ها قرار دارند.

### 3.2 تفاوت طرح اولیه با پیاده‌سازی نهایی

کد نهایی (`starShape`) از طرح اولیه دقیق‌تر و منعطف‌تر است:

| جنبه | طرح اولیه (`Star12_Generator`) | پیاده‌سازی نهایی (`starShape`) |
|---|---|---|
| روش تشخیص داخل ستاره | مقایسه $r^2$ با $R_{in}^2$ و $R_{out}^2$ | شعاع مرز وابسته به زاویه، با فرمول قطبی |
| ریاضیات | عدد صحیح و ثابت‌های LUT، بدون جذر | `real` با `sqrt` و `arctan` و `floor` |
| سنتزپذیری | قابل سنتز | فقط شبیه‌سازی |
| جهت محور $y$ | $dy = \text{pixel\_y} - Y_c$ | $dy = \text{center\_y} - \text{pixel\_y}$ (محور رو به بالا) |
| نمایش نتیجه | Python و Matplotlib | Testbench، فایل `star12.pgm` و تبدیل به PNG |

## 4. ایده ریاضی: مرز ستاره در مختصات قطبی

به‌جای رسم ضلع‌ها با معادله خط، هر پیکسل با دو عدد توصیف می‌شود:

- **شعاع (`radius`):** فاصله پیکسل تا مرکز.
- **زاویه (`angle`):** جهت پیکسل نسبت به مرکز.

برای هر زاویه، شعاعی به نام **شعاع مرز (`boundary_radius`)** تعریف می‌شود. اگر `radius <= boundary_radius` باشد، پیکسل داخل ستاره است.

**چرا 12پر؟** دایره $360^\circ$ دارد و 12 پر یعنی هر پر یک سکتور $30^\circ$ است ($360 \div 12 = 30$، برابر $\pi/6$ رادیان، یعنی `SECTOR_ANGLE = PI / 6.0`).

**شکل مرز در هر سکتور $30^\circ$:**

- روی زاویه‌های مضرب $30^\circ$ ($0^\circ$، $30^\circ$، $60^\circ$ و...) **نوک پر** قرار دارد و شعاع مرز برابر `OUTER_RADIUS = 100.0` است.
- وسط دو نوک (زاویه‌های $15^\circ$، $45^\circ$ و...) **فرورفتگی** قرار دارد و شعاع مرز برابر `INNER_RADIUS = 55.0` است.
- بین این دو نقطه، شعاع مرز **به‌صورت خطی** تغییر می‌کند و لبه‌های مستقیم ستاره را می‌سازد.

| موقعیت در سکتور $30^\circ$ | مقدار `position` | شعاع مرز (`boundary_radius`) |
|---|---|---|
| نوک پر | `0.0` | `100.0` |
| نیمه راه تا فرورفتگی | `0.25` | `77.5` |
| فرورفتگی | `0.5` | `55.0` |
| نیمه راه تا نوک بعدی | `0.25` (پس از قرینه‌سازی) | `77.5` |

![star shape 12](images/star12.png)

## 5. توضیح بخش‌به‌بخش طراحی (`main.vhd`)

در کد فعلی (`main.vhd`)، طراحی به دو زیربلوک `star_geometry` و `star_color` تقسیم شده و در ماژول سطح بالای `starShape` با معماری `Structural` به هم متصل شده‌اند.

### 5.1 کتابخانه‌ها

در کد فعلی از کتابخانه‌های زیر استفاده شده است:

```vhdl
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.MATH_REAL.ALL;
```

| کتابخانه | کاربرد در این پروژه |
|---|---|
| `STD_LOGIC_1164` | تعریف نوع‌های `std_logic` و `std_logic_vector` برای پورت‌ها و سیگنال‌ها |
| `MATH_REAL` | توابع ریاضی `sqrt`، `arctan` و `floor` و محاسبات ممیز شناور با نوع `real` در `star_geometry` |

### 5.2 Entity سطح بالا: `starShape`

```vhdl
entity starShape is
    port (
        clk        : in  std_logic;
        reset      : in  std_logic;
        enable     : in  std_logic;
        pixel_x    : in  integer range 0 to 1023;
        pixel_y    : in  integer range 0 to 1023;
        center_x   : in  integer range 0 to 1023;
        center_y   : in  integer range 0 to 1023;
        pattern_on : out std_logic;
        rgb_out    : out std_logic_vector(11 downto 0)
    );
end starShape;
```

| پورت | جهت | توضیح |
|---|---|---|
| `clk` | ورودی | کلاک؛ در `star_color` خروجی در لبه بالارونده به‌روز می‌شود |
| `reset` | ورودی | با مقدار `'1'`، خروجی‌های `pattern_on` و `rgb_out` را فوراً صفر می‌کند |
| `enable` | ورودی | در صورت `'1'` و قرار داشتن پیکسل داخل ستاره، خروجی فعال و طلایی می‌شود |
| `pixel_x`, `pixel_y` | ورودی | مختصات پیکسل مورد بررسی |
| `center_x`, `center_y` | ورودی | مختصات مرکز ستاره |
| `pattern_on` | خروجی | `'1'` یعنی پیکسل داخل ستاره است (در حالت فعال) |
| `rgb_out` | خروجی | رنگ 12بیتی پیکسل (`11 downto 0`) |

### 5.3 ثابت‌ها در زیربلوک‌ها

در `star_geometry`:

```vhdl
constant PI           : real := 3.14159265358979323846;
constant TWO_PI       : real := 2.0 * PI;
constant SECTOR_ANGLE : real := PI / 6.0; -- 12 points => 30 degrees per sector
constant OUTER_RADIUS : real := 100.0;
constant INNER_RADIUS : real := 55.0;
```

در `star_color`:

```vhdl
constant GOLDEN_COLOR     : std_logic_vector(11 downto 0) := "111110100000";
constant BACKGROUND_COLOR : std_logic_vector(11 downto 0) := "000100010011";
```

### 5.4 ساختار Processها و Reset

- **`star_geometry`:** دارای یک `process(pixel_x, pixel_y, center_x, center_y)` ترکیبی است که با تغییر مختصات پیکسل یا مرکز، مقدار `inside_star` را محاسبه می‌کند. متغیرهای داخلی آن `dx`، `dy`، `radius`، `angle`، `position` و `boundary_radius` از نوع `real` هستند.
- **`star_color`:** دارای یک `process(clk, reset)` ترتیبی است:
  - اگر `reset = '1'` باشد: `pattern_on <= '0'` و `rgb_out <= (others => '0')`.
  - در `rising_edge(clk)`: اگر `(enable = '1') and (inside_star = '1')` باشد، `pattern_on <= '1'` و `rgb_out <= GOLDEN_COLOR`؛ در غیر این صورت `pattern_on <= '0'` و `rgb_out <= BACKGROUND_COLOR`.

### 5.5 محاسبات هندسی در `star_geometry`، گام به گام

1. **اختلاف مختصات نسبت به مرکز:**
   ```vhdl
   dx := real(pixel_x - center_x);
   dy := real(center_y - pixel_y);
   ```
2. **محاسبه شعاع:**
   ```vhdl
   radius := sqrt(dx * dx + dy * dy);
   ```
3. **محاسبه زاویه و تبدیل به بازه $0$ تا $2\pi$:**
   ```vhdl
   if (dx = 0.0) and (dy = 0.0) then
       angle := 0.0;
   else
       angle := arctan(dy, dx);
   end if;

   if angle < 0.0 then
       angle := angle + TWO_PI;
   end if;
   ```
4. **نرمال‌سازی درون سکتور $30^\circ$ و قرینه‌سازی:**
   ```vhdl
   position := angle / SECTOR_ANGLE;
   position := position - floor(position);
   if position > 0.5 then
       position := 1.0 - position;
   end if;
   ```
5. **محاسبه شعاع مرز و تعیین `inside_star`:**
   ```vhdl
   boundary_radius := INNER_RADIUS
       + (OUTER_RADIUS - INNER_RADIUS) * (1.0 - position * 2.0);

   if radius <= boundary_radius then
       inside_star <= '1';
   else
       inside_star <= '0';
   end if;
   ```

### 5.6 خلاصه رفتار خروجی‌ها

| شرایط | `pattern_on` | `rgb_out` |
|---|---|---|
| `reset = '1'` | `'0'` | `"000000000000"` |
| `enable = '0'` یا `inside_star = '0'` (پس از لبه بالارونده `clk`) | `'0'` | `BACKGROUND_COLOR` (`"000100010011"`) |
| `enable = '1'` و `inside_star = '1'` (پس از لبه بالارونده `clk`) | `'1'` | `GOLDEN_COLOR` (`"111110100000"`) |

## 6. توضیح بخش‌به‌بخش Testbench (`starshape_TB.vhd`)

در `starshape_TB.vhd`:

- از کتابخانه‌های `IEEE.STD_LOGIC_1164.ALL` و `STD.TEXTIO.ALL` استفاده شده و نام `entity` برابر `starShape_TB` و نام `architecture` برابر `Testbench` است.
- سیگنال‌های `center_x` روی `320` و `center_y` روی `240` مقداردهی اولیه شده‌اند، `CLK_PERIOD` برابر `10 ns` است و فایل خروجی `"star12.pgm"` برای نوشتن باز می‌شود.
- پس از `20 ns` ریست (`reset <= '1'`, `enable <= '0'`)، مقادیر `reset <= '0'` و `enable <= '1'` اعمال می‌شوند و با انتظار تا `falling_edge(clk)`، سرآیند فایل PGM (`P2`، `201 201`، `255`) نوشته می‌شود.
- در حلقه‌های تو در توی `y in 140 to 340` و `x in 220 to 420`:
  ```vhdl
  pixel_x <= x;
  pixel_y <= y;

  -- star_color samples inside_star on rising_edge(clk)
  wait until rising_edge(clk);
  wait for 1 ns;

  if pattern_on = '1' then
      pixel_value := 255;
  else
      pixel_value := 0;
  end if;
  ```
- در پایان، `file_close(image_file)` اجرا می‌شود، پیام `"Image generation completed: star12.pgm"` با سطح `note` چاپ می‌شود و `wait;` فرآیند تحریک را متوقف می‌کند.

## 7. اجرای شبیه‌سازی و نتایج

در شبیه‌سازی `500 us` در Active-HDL:
- تمام `40,401` پیکسل (`201 × 201`) طی حدود `404 us` پردازش می‌شوند و فایل `star12.pgm` تکمیل می‌شود.

> **[محل قرارگیری عکس چهارم - `Waveform.jpg`]**
> این تصویر را در اینجا (بخش شبیه‌سازی و بررسی Waveform) قرار دهید. در تصویر، محیط شبیه‌سازی Active-HDL (`starShape12.awc`)، سیگنال‌های `clk`، `reset`، `enable`، `pixel_x`، `pixel_y`، `center_x`، `center_y`، `pattern_on`، `rgb_out` و `CLK_PERIOD = 10 ns` دیده می‌شوند.

![شبیه‌سازی و Waveform](images/Waveform.jpg)

![شبیه‌سازی 500 us و Waveform](images/sample3.png)

**نتیجه نهایی:** فایل `star12.pgm` تصویری خاکستری/سیاه‌وسفید است که بر اساس مقدار `pattern_on` (`255` یا `0`) ساخته می‌شود و پس از تبدیل به PNG به‌صورت زیر قابل مشاهده است:

![star shape 12](images/star12.png)

## 8. محدودیت‌ها و نکات

- **عدم سنتزپذیری مستقیم:** استفاده از نوع `real` و توابع `MATH_REAL` (`sqrt`، `arctan`، `floor`) در `star_geometry` و دستورهای شبیه‌سازی در `starshape_TB.vhd` این کد را به یک مدل شبیه‌سازی محدود می‌کند.
- **پیاده‌سازی روی FPGA:** برای پیاده‌سازی سخت‌افزاری باید محاسبات به منطق عدد صحیح/ثابت، الگوریتم CORDIC یا جدول‌های جستجو (LUT) تبدیل شوند.
- **تغییر ابعاد و تعداد پرها:** با تغییر `OUTER_RADIUS`، `INNER_RADIUS` و `SECTOR_ANGLE` (مثلاً `PI / N` برای ستاره $2N$ پر)، بازه پیمایش در Testbench و ابعاد تصویر PGM نیز باید متناسب تنظیم شوند.

## 9. نسخه 2: معماری ساختاری و Port Map

### 9.1 ساختار کلی و نمودار بلوکی

در معماری `Structural` فایل `main.vhd`، مدار به دو بلوک مجزا تقسیم شده است:
- **`u_geometry` (`star_geometry`):** محاسبه هندسی و تعیین `inside_star`.
- **`u_color` (`star_color`):** ثبت وضعیت در لبه بالارونده `clk` و تولید `pattern_on` و `rgb_out`.
- **`starShape`:** اتصال این دو بلوک از طریق سیگنال داخلی `inside_star_s`.

> **[محل قرارگیری عکس اول - `StarShape.jpg`]**
> این تصویر را در اینجا (نمای کلی معماری ساختاری `starShape.bde`) قرار دهید. تصویر نحوه اتصال بلوک `u_geometry` به `u_color` و پورت‌های ورودی/خروجی `starShape` را نشان می‌دهد.

![نمودار بلوکی سطح بالا - starShape](images/StarShape.jpg)

### 9.2 بلوک هندسه (`star_geometry`)

> **[محل قرارگیری عکس دوم - `StarGeometry.jpg`]**
> این تصویر را در اینجا (توضیح بلوک `star_geometry.bde`) قرار دهید. تصویر ورودی‌های `pixel_x`، `pixel_y`، `center_x`، `center_y`، خروجی `inside_star` و ثابت‌های `PI`، `TWO_PI`، `SECTOR_ANGLE`، `OUTER_RADIUS` و `INNER_RADIUS` را نمایش می‌دهد.

![بلوک هندسه - star_geometry](images/StarGeometry.jpg)

### 9.3 بلوک رنگ و خروجی (`star_color`)

> **[محل قرارگیری عکس سوم - `StarColor.jpg`]**
> این تصویر را در اینجا (توضیح بلوک `star_color.bde`) قرار دهید. تصویر ورودی‌های `clk`، `reset`، `enable`، `inside_star`، خروجی‌های `pattern_on` و `rgb_out(11:0)` و ثابت‌های `GOLDEN_COLOR` و `BACKGROUND_COLOR` را نمایش می‌دهد.

![بلوک رنگ - star_color](images/StarColor.jpg)

### 9.4 اتصال داخلی در `starShape`

در معماری `Structural` فایل `main.vhd`، سیم داخلی به‌صورت زیر تعریف و متصل شده است:

```vhdl
signal inside_star_s : std_logic;
begin
    u_geometry : star_geometry
        port map (
            pixel_x     => pixel_x,
            pixel_y     => pixel_y,
            center_x    => center_x,
            center_y    => center_y,
            inside_star => inside_star_s
        );

    u_color : star_color
        port map (
            clk         => clk,
            reset       => reset,
            enable      => enable,
            inside_star => inside_star_s,
            pattern_on  => pattern_on,
            rgb_out     => rgb_out
        );
```

### 9.5 ترتیب کامپایل و اجرا

1. ابتدا `main.vhd` و سپس `starshape_TB.vhd` را کامپایل کنید.
2. `starShape_TB` را به عنوان Top-Level شبیه‌سازی انتخاب کنید.
3. شبیه‌سازی را به مدت `500 us` اجرا کنید تا فایل `star12.pgm` ایجاد شود.

## 10. واژه‌نامه

| واژه | معنی |
|---|---|
| Entity | تعریف پورت‌های ورودی و خروجی یک ماژول VHDL |
| Architecture | توصیف رفتار یا ساختار داخلی یک Entity |
| Structural | سبک توصیف مدار با نمونه‌سازی و اتصال زیربلوک‌ها (`port map`) |
| Behavioral | توصیف عملکرد الگوریتمی یا منطقی یک بلوک |
| Testbench | محیط شبیه‌سازی برای اعمال محرک‌ها و بررسی خروجی مدار |
| Process | بلوک اجرایی که دستورهایش در آن به‌صورت ترتیبی اجرا می‌شوند |
| Variable | متغیر محلی داخل `process` که مقدارش بلافاصله به‌روز می‌شود |
| Signal | سیگنال ارتباطی بین فرآیندها یا بلوک‌ها که مقدارش با تاخیر دلتا/کلاک به‌روز می‌شود |
| Waveform | نمودار زمانی تغییر مقادیر سیگنال‌ها در طول شبیه‌سازی |
| PGM | فرمت ساده تصویر خاکستری مبتنی بر متن (در اینجا `P2`) |
| RGB 4-4-4 | نمایش رنگ 12بیتی با 4 بیت برای هر کانال قرمز، سبز و آبی |