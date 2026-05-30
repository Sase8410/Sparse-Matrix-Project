function results = run_synthetic_experiments()
    rng(0);

    m = 50;     
    n = 50;     
    x = randn(n,1);

    x_enc = encrypt_vector(x);

    patterns = {'random', 'block', 'band', 'rowcol'};
    densities = [0.1, 0.25, 0.4, 0.6, 0.8];

    idx = 1; 

    for p = 1:numel(patterns)
        pattern = patterns{p};

        for d = 1:numel(densities)
            density = densities(d);

            W = generate_sparse_weight(m, n, pattern, density, struct());

            cost_tracker('reset');

            y_enc = matvec(W, x_enc); 

            y = decrypt_vector(y_enc);
            y_plain = W * x;
            mse_val = mean((y - y_plain).^2);

            stats = cost_tracker('get');

            results(idx).pattern  = pattern;
            results(idx).density  = density;
            results(idx).adds     = stats.adds;
            results(idx).muls     = stats.muls;
            results(idx).mse      = mse_val;
            results(idx).nnz      = nnz(W);
            results(idx).matrix   = W;   

            idx = idx + 1;
        end
    end
end
