# Statistical Analysis of Health, Education, and Development (2022)

Dự án này thực hiện phân tích thống kê kinh tế lượng cơ bản cho **Assessment 1** thuộc course **ECON1313/1327: Basic Econometrics (S3-2025)** tại RMIT University Vietnam. Nghiên cứu tập trung đánh giá mối quan hệ giữa chi tiêu chính phủ cho y tế, giáo dục với hiệu quả kinh tế và phát triển con người.

## 📌 Tổng quan dự án

- **Cụm dữ liệu (Cluster):** Cluster 2 – Các quốc gia kém phát triển (*Underdeveloped Countries*)
- **Năm dữ liệu:** 2022 (dữ liệu chéo – *cross-sectional data*)
- **Kích thước mẫu:** $n = 31$
- **Công cụ phân tích:** R / RStudio
- **Nguồn dữ liệu:** World Bank (World Development Indicators - WDI)

### Các biến trong bộ dữ liệu

| Biến | Mã WDI | Định nghĩa | Đơn vị |
| :--- | :--- | :--- | :--- |
| `GDP.per.cap` | `NY.GDP.PCAP.KD` | GDP thực bình quân đầu người (giá cố định năm 2015) | US\$ |
| `Gov.Health.Exp` | `SH.XPD.CHEX.GD.ZS` | Tổng chi tiêu y tế (% GDP) | % |
| `Gov.Edu.Exp` | `SE.XPD.TOTL.GD.ZS` | Tổng chi tiêu công cho giáo dục (% GDP) | % |
| `Life.Exp` | `SP.DYN.LE00.IN` | Tuổi thọ trung bình khi sinh | Năm |

---

## 📂 Cấu trúc thư mục

```text
├── docs/Assignment1_S3_2025.pdf             # Đề bài & hướng dẫn nộp bài
├── src/
|   ├── Assigment.R                          # Mã nguồn R thực hiện toàn bộ phân tích
|   └── Underdeveloped_Countries_C2.RData    # Dữ liệu gốc Cluster 2 (cần đặt cùng thư mục với script)
├── results/
|   ├── plots/
|   |   ├── q1_histogram_gdp.pdf             # Biểu đồ Histogram phân phối GDP bình quân đầu người
|   |   ├── q1_scatter_health_life.pdf       # Biểu đồ Scatterplot giữa Chi tiêu Y tế & Tuổi thọ
|   |   └── q3_test_viz.pdf                  # Biểu đồ minh họa kiểm định giả thuyết Z-test
|   └── tables/
|       ├── summary_table.xlsx               # Bảng thống kê mô tả (Mean, Median, SD)
|       ├── ci_table.xlsx                    # Bảng khoảng tin cậy 95% và 99%
|       └── hypothesis_results.xlsx          # Bảng kết quả so sánh kiểm định ở α = 0.05 và α = 0.01
└── README.md                                # Tài liệu mô tả dự án
```

---

## ⚙️ Yêu cầu môi trường & Thư viện R

Đảm bảo bạn đã cài đặt **R** và **RStudio**. Trước khi chạy script, hãy cài đặt các gói thư viện sau (nếu chưa có):

```r
install.packages(c("tidyverse", "ggplot2", "scales", "gridExtra", "writexl", "rstudioapi"))
```

---

## 🚀 Hướng dẫn chạy mã nguồn

1. Đặt file dữ liệu `Underdeveloped_Countries_C2.RData` vào cùng thư mục với file `Assigment.R`.
2. Mở file `Assigment.R` bằng **RStudio**.
3. Chạy toàn bộ script (`Ctrl + Alt + R` trên Windows hoặc `Cmd + Option + R` trên macOS).
   - Script sẽ tự động thiết lập thư mục làm việc (`setwd`) theo vị trí file đang mở thông qua `rstudioapi`.
4. Sau khi chạy xong, các biểu đồ (`.pdf`) và bảng kết quả (`.xlsx`) sẽ được xuất trực tiếp ra cùng thư mục.

---

## 📊 Nội dung phân tích trong `Assigment.R`

1. **Question 1 – Understanding the Data**
   - Tính toán các chỉ số thống kê mô tả: trung bình (*Mean*), trung vị (*Median*), độ lệch chuẩn (*Standard Deviation*) cho 4 biến.
   - Trực quan hóa dữ liệu:
     - **Histogram** của `GDP.per.cap` (`q1_histogram_gdp.pdf`).
     - **Scatterplot** thể hiện mối quan hệ giữa `Gov.Health.Exp` và `Life.Exp` kèm đường hồi quy tuyến tính (`q1_scatter_health_life.pdf`).
2. **Question 2 – Confidence Interval Analysis**
   - Xây dựng khoảng tin cậy **95%** và **99%** cho giá trị trung bình tổng thể của cả 4 biến dựa trên phân phối $t$.
   - Tính sai số chuẩn ($SE$), cận dưới, cận trên và độ rộng khoảng tin cậy (*CI Width*).
3. **Question 3 – Hypothesis Testing and Policy Insight**
   - Thực hiện kiểm định hai phía **Z-test** (do biết trước $\sigma = 5$ đối với Cluster 2) để kiểm tra xem tuổi thọ trung bình của các nước kém phát triển có khác mức trung bình toàn cầu ($\mu_0 = 73.4$ năm) hay không:
     - $H_0: \mu = 73.4$
     - $H_1: \mu \neq 73.4$
   - So sánh kết quả kiểm định ở hai mức ý nghĩa $\alpha = 0.05$ và $\alpha = 0.01$.
   - **Kết quả chính từ biểu đồ:** $Z\text{-statistic} = -10.611$, $p\text{-value} = 0$, bác bỏ $H_0$ ở cả hai mức ý nghĩa $\alpha = 0.05$ và $\alpha = 0.01$.
   - Xuất biểu đồ vùng bác bỏ và thống kê kiểm định (`q3_test_viz.pdf`).

---

## 📝 Submission

- Báo cáo cuối cùng phải nộp dưới định dạng **Word (.docx)** kèm theo file mã nguồn **R (.R)** để đối chiếu khả năng tái lập kết quả.
- Giới hạn từ: **1200 words ($\pm 10\%$)**, font **Times New Roman 12 pt**, được trích dẫn theo chuẩn **RMIT Harvard**.
- **Không dùng ảnh chụp màn hình (screenshot)** cho bảng biểu hoặc đồ thị từ RStudio; sử dụng chức năng Export/Copy to Clipboard cho đồ thị và lập bảng trực tiếp trong Word.
- Cần ghi rõ **AI Acknowledgment** theo quy định của môn học nếu có sử dụng AI hỗ trợ cú pháp/debug R.
