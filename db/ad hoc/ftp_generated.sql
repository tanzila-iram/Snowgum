-- Script to update ftp_generated to be false where ftp_generated_at not been updated
-- Also ensure we update only where not shipped, paid, or complete.
-- Once paid AND complete, FTP should be generated and the flag becomes true and date updated.
-- Once Stamina process the record, it should become "shipped".
UPDATE spree_orders SET ftp_generated = false
WHERE ftp_generated_at = '1970-01-01 00:00:00.000000' AND ftp_generated = true
  AND (shipment_state <> 'shipped' OR shipment_state IS NULL)
  AND (payment_state <> 'paid' OR state <> 'complete');
