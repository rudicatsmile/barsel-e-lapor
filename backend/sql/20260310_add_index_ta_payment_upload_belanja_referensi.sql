ALTER TABLE ta_payment_upload_belanja
ADD INDEX idx_ta_payment_upload_belanja_referensi (referensi),
ADD INDEX idx_ta_payment_upload_belanja_kdbelanja (kdbelanja),
ADD INDEX idx_ta_payment_upload_belanja_referensi_kdbelanja (referensi, kdbelanja);
