require "openssl"
require "securerandom"

class AdminUser < ApplicationRecord
  PBKDF2_ITERATIONS = 210_000
  PBKDF2_KEY_LENGTH = 32

  attr_reader :password
  attr_accessor :password_confirmation

  before_validation :normalize_email

  validates :name, presence: true, length: { minimum: 2, maximum: 80 }
  validates :email, presence: true, uniqueness: { case_sensitive: false }, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :password_digest, presence: true
  validates :password, length: { minimum: 8 }, confirmation: true, if: -> { password.present? || new_record? }

  def password=(plain)
    @password = plain
    return if plain.blank?

    salt = SecureRandom.hex(16)
    hash = OpenSSL::PKCS5.pbkdf2_hmac(plain, salt, PBKDF2_ITERATIONS, PBKDF2_KEY_LENGTH, "SHA256").unpack1("H*")
    self.password_digest = "pbkdf2_sha256$#{PBKDF2_ITERATIONS}$#{salt}$#{hash}"
  end

  def authenticate(plain)
    return false if plain.blank? || password_digest.blank?

    algo, iter_str, salt, expected_hex = password_digest.split("$", 4)
    return false unless algo == "pbkdf2_sha256" && salt.present? && expected_hex.present?

    computed_hex = OpenSSL::PKCS5.pbkdf2_hmac(
      plain.to_s,
      salt,
      iter_str.to_i,
      PBKDF2_KEY_LENGTH,
      "SHA256"
    ).unpack1("H*")

    return false unless computed_hex.bytesize == expected_hex.bytesize

    ActiveSupport::SecurityUtils.secure_compare(computed_hex, expected_hex) ? self : false
  end

  private

  def normalize_email
    self.email = email.to_s.strip.downcase
  end
end
