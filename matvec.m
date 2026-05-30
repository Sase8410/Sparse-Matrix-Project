function y_enc = matvec(W, x_enc)
    [m, n] = size(W);

    if size(x_enc, 1) ~= n || size(x_enc, 2) ~= 1
        error('he_matvec:DimMismatch', ...
              'W is %d x %d, but x_enc is %d x %d (expected %d x 1).', ...
              m, n, size(x_enc,1), size(x_enc,2), n);
    end

    y_enc(m, 1) = EncryptedNumber(0);

    for i = 1:m
        acc = EncryptedNumber(0);
        for j = 1:n
            w_ij = W(i, j);
            if w_ij ~= 0
                prod = w_ij * x_enc(j);
                acc = acc + prod;
            end
        end
        y_enc(i) = acc;
    end
end