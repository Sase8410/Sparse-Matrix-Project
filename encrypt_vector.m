function x_enc = encrypt_vector(x)
    validateattributes(x, {'numeric'}, {'real','finite'}, 'encrypt_vector', 'x');

    x_enc = arrayfun(@(v) EncryptedNumber(v), x);
    x_enc = reshape(x_enc, size(x)); 
end