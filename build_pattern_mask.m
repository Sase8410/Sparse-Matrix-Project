function mask = build_pattern_mask(m, n, pattern, density)
    W_tmp = generate_sparse_weight(m, n, pattern, density, struct());
    mask = double(W_tmp ~= 0);
end