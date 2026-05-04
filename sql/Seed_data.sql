USE Mind_anchor;
GO

-- Xóa data cũ (nếu có) để test không bị lỗi (Thứ tự xóa: Bảng con -> Bảng cha)
DELETE FROM Appointments;
DELETE FROM TestResults;
DELETE FROM Doctors;
-- Lưu ý: Không delete Users nếu bạn muốn giữ lại 800+ users từ file CSV. 
-- Đoạn dưới đây chèn thêm vài user đặc biệt để test.

-- 1. Chèn Doctors (Bác sĩ)
INSERT INTO Doctors (full_name, specialty) VALUES 
(N'Dr. Nguyễn Văn Tâm', 'Clinical Psychology'),
(N'Dr. Trần Thị Bình', 'Psychiatry'),
(N'Dr. Lê Trọng Khang', 'Cognitive Behavioral Therapy');

-- 2. Chèn Users (Bệnh nhân/Người dùng)
INSERT INTO Users (email, password_hash, full_name, created_at) VALUES 
('test1@mindanchor.com', 'hash123', N'Bệnh nhân A - Normal', GETDATE()),
('test2_edge@domain.co.uk', 'hash456', N'Bệnh nhân B - Edge case email', GETDATE()),
('admin@mindanchor.com', 'hash789', N'Admin System', GETDATE()),
('user_stress@gmail.com', 'hashabc', N'Người dùng bị Stress nặng', GETDATE()),
('newbie@yahoo.com', 'hashdef', N'Khách mới đăng ký', GETDATE());

-- Lấy ID của Doctor và User vừa tạo để chèn vào bảng con
DECLARE @Doc1 INT = (SELECT doctor_id FROM Doctors WHERE full_name = N'Dr. Nguyễn Văn Tâm');
DECLARE @Doc2 INT = (SELECT doctor_id FROM Doctors WHERE full_name = N'Dr. Trần Thị Bình');
DECLARE @User1 INT = (SELECT user_id FROM Users WHERE email = 'test1@mindanchor.com');
DECLARE @UserStress INT = (SELECT user_id FROM Users WHERE email = 'user_stress@gmail.com');

-- 3. Chèn Test Results (Bài test tâm lý)
INSERT INTO TestResults (user_id, test_type, total_score, risk_level, created_at) VALUES 
(@User1, 'PHQ-9', 4, N'Bình thường (Low)', GETDATE()),
(@User1, 'GAD-7', 5, N'Nhẹ (Mild)', DATEADD(day, -5, GETDATE())),
(@UserStress, 'PHQ-9', 24, N'Nghiêm trọng (Severe)', GETDATE()),
(@UserStress, 'GAD-7', 18, N'Nặng (Severe)', DATEADD(day, -2, GETDATE())),
(@User1, 'Covid Anxiety', 10, N'Vừa (Medium)', GETDATE());
-- (Thêm 5 record tương tự cho các user khác để đủ 10 test)

-- 4. Chèn Appointments (Lịch hẹn)
-- Chú ý: Ta phải dùng DATEADD để tạo ngày trong TƯƠNG LAI, nếu không Trigger ở Phần 9 sẽ chặn lại!
INSERT INTO Appointments (user_id, doctor_id, appointment_date, status) VALUES 
(@User1, @Doc1, DATEADD(day, 2, GETDATE()), 'Confirmed'), -- Khám sau 2 ngày
(@User1, @Doc2, DATEADD(day, 7, GETDATE()), 'Pending'),   -- Khám tuần sau
(@UserStress, @Doc1, DATEADD(hour, 5, GETDATE()), 'Confirmed'), -- Khám gấp
(@UserStress, @Doc2, DATEADD(day, 14, GETDATE()), 'Cancelled'); -- Đã hủy