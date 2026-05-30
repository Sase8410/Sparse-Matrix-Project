function x = decrypt_vector(x_enc)
    if ~isa(x_enc, 'EncryptedNumber')
        error('decrypt_vector:InvalidInput', ...
              'Input must be an array of EncryptedNumber.');
    end

    x = arrayfun(@(z) double(z), x_enc);
    x = reshape(x, size(x_enc));
end