import pandas as pd
import pyodbc
import uuid

# 1. Đọc và làm sạch dữ liệu CSV
print("Đang đọc file CSV...")
df = pd.read_csv('data/mental_health_finaldata_1.csv')
df = df.fillna('Unknown') # Trám tất cả các ô trống bằng chữ 'Unknown' để tránh lỗi SQL

# 2. Kết nối với SQL Server
print("Đang kết nối database...")
conn = pyodbc.connect(
    'DRIVER={ODBC Driver 18 for SQL Server};'
    'SERVER=DESKTOP-NAN6FPF; ' # <--- ĐỔI TÊN SERVER CỦA BẠN VÀO ĐÂY
    'DATABASE=Mind_anchor;'
    'Trusted_Connection=yes;'
    'TrustServerCertificate=yes;'

)
cursor = conn.cursor()

# 3. Xử lý và Import từng dòng dữ liệu
print("Bắt đầu đẩy dữ liệu vào Database...")
for index, row in df.iterrows():
    
    # --- PHẦN A: TẠO USER ---
    # Bảng Users bắt buộc email phải UNIQUE. Ta dùng uuid để tạo email giả lập không bao giờ trùng.
    fake_email = f"user_{uuid.uuid4().hex[:8]}@mindanchor.test"
    fake_password = "hashed_password_placeholder" # Thực tế sẽ dùng thư viện bcrypt để mã hóa
    fake_name = f"User {index + 1}"

    # Insert vào bảng Users và lấy ra ID. Lệnh OUTPUT INSERTED.user_id cực kỳ quan trọng
    # để biết User vừa tạo mang số báo danh bao nhiêu.
    cursor.execute("""
        INSERT INTO Users (email, password_hash, full_name, age_group, gender, occupation)
        OUTPUT INSERTED.user_id
        VALUES (?, ?, ?, ?, ?, ?)
    """, (fake_email, fake_password, fake_name, row['Age'], row['Gender'], row['Occupation']))
    
    # Lấy ID của user vừa được tạo
    user_id = cursor.fetchone()[0]

    # --- PHẦN B: IMPORT VÀO BẢNG KHẢO SÁT ---
    # Bây giờ ta đã có user_id (Khóa ngoại), ta có thể chèn kết quả khảo sát một cách an toàn.
    cursor.execute("""
        INSERT INTO SurveyResponses (
            user_id, age_group, gender, occupation, days_indoors, 
            growing_stress, quarantine_frustrations, changes_habits, 
            mental_health_history, weight_change, mood_swings, 
            coping_struggles, work_interest, social_weakness
        )
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
    """, (
        user_id, row['Age'], row['Gender'], row['Occupation'], row['Days_Indoors'],
        row['Growing_Stress'], row['Quarantine_Frustrations'], row['Changes_Habits'],
        row['Mental_Health_History'], row['Weight_Change'], row['Mood_Swings'],
        row['Coping_Struggles'], row['Work_Interest'], row['Social_Weakness']
    ))

# 4. Xác nhận lưu (Commit) và đóng kết nối
conn.commit()
conn.close()
print("✅ Đã import dữ liệu thành công hoàn tất!")
