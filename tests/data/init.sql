-- The database and the users of the tests, one for each way to authenticate.
CREATE DATABASE lerta_test;
CREATE USER 'sha2'@'%' IDENTIFIED WITH caching_sha2_password BY 'sha2 secret';
CREATE USER 'native'@'%' IDENTIFIED WITH mysql_native_password BY 'native secret';
CREATE USER 'empty'@'%' IDENTIFIED WITH caching_sha2_password BY '';
CREATE USER 'other'@'%' IDENTIFIED WITH sha256_password BY 'other secret';
CREATE USER 'tls'@'%' IDENTIFIED WITH caching_sha2_password BY 'tls secret' REQUIRE SSL;
GRANT ALL ON lerta_test.* TO 'sha2'@'%', 'native'@'%', 'empty'@'%', 'tls'@'%';

-- A procedure of two results, of which a client reads the first.
DELIMITER //
CREATE PROCEDURE lerta_test.two_results()
BEGIN
  SELECT 1 AS first;
  SELECT 2 AS second;
END //
DELIMITER ;
