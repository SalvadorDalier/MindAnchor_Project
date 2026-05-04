-- 1. Đảm bảo email format đúng (Có chứa @ và dấu chấm)
ALTER TABLE Users
ADD CONSTRAINT CHK_Users_EmailFormat CHECK (email LIKE '%_@__%.__%');

-- 2. Status của Appointment chỉ được nằm trong danh sách cho phép
ALTER TABLE Appointments
ADD CONSTRAINT CHK_Appointments_Status 
CHECK (status IN ('Pending', 'Confirmed', 'Completed', 'Cancelled'));

-- 3. Test score phải hợp lệ (Gộp nhiều loại test vào 1 constraint)
ALTER TABLE TestResults
ADD CONSTRAINT CHK_TestResults_ScoreRange 
CHECK (
    (test_type = 'PHQ-9' AND total_score BETWEEN 0 AND 27) OR
    (test_type = 'GAD-7' AND total_score BETWEEN 0 AND 21) OR
    (test_type NOT IN ('PHQ-9', 'GAD-7') AND total_score >= 0)
);
GO

-- 4. Appointment date KHÔNG được ở quá khứ
-- Hàm GETDATE() không dùng trực tiếp trong CHECK constraint được, ta dùng TRIGGER
CREATE TRIGGER trg_PreventPastAppointments
ON Appointments
AFTER INSERT, UPDATE
AS
BEGIN
    -- Nếu ngày hẹn (appointment_date) nhỏ hơn thời điểm hiện tại
    IF EXISTS (SELECT 1 FROM inserted WHERE appointment_date < GETDATE())
    BEGIN
        RAISERROR ('Lỗi Validation: Ngày đặt lịch khám không được nằm trong quá khứ!', 16, 1);
        ROLLBACK TRANSACTION; -- Hủy bỏ thao tác Insert/Update
    END
END;
GO