USE Mind_anchor;
GO

-- 1. Lấy lịch sử test của 1 user (Lọc theo user_id)
-- user_id đã là Foreign Key, nhưng tạo Non-Clustered Index sẽ tăng tốc JOIN và WHERE cực nhanh.
CREATE NONCLUSTERED INDEX IX_TestResults_UserID ON TestResults(user_id);

-- 2. Tìm doctor theo specialty
CREATE NONCLUSTERED INDEX IX_Doctors_Specialty ON Doctors(specialty);

-- 3. Lấy appointments trong 1 tuần (Lọc theo khoảng thời gian)
CREATE NONCLUSTERED INDEX IX_Appointments_Date ON Appointments(appointment_date);

-- 4. Dashboard (Dashboard thường nhóm theo tháng/năm tạo)
CREATE NONCLUSTERED INDEX IX_Users_CreatedAt ON Users(created_at);
CREATE NONCLUSTERED INDEX IX_TestResults_CreatedAt ON TestResults(created_at);

-- 5. Report: phân bố risk_level (Dùng cho Aggregate functions như COUNT)
CREATE NONCLUSTERED INDEX IX_TestResults_RiskLevel ON TestResults(risk_level);