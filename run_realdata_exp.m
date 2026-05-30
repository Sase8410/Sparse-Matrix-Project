function results = run_realdata_exp()
    rng(1);

    try
        if isfile('iris.csv')
            fprintf('Loading iris.csv (real dataset)...\n');
            T = readtable('iris.csv');

            X = table2array(T(:,1:4));    

            species = string(T.species);
            classes = unique(species);
            C = numel(classes);

            y_numeric = zeros(numel(species), 1);
            for c = 1:C
                y_numeric(species == classes(c)) = c;
            end
        else
            error('iris.csv not found');
        end

    catch
        fprintf('Iris CSV not found – using synthetic 3-class dataset instead.\n');

        C = 3;
        d = 4;
        N_per = 50;
        N = C * N_per;

        X = zeros(N, d);
        y_numeric = zeros(N, 1);

        means = [0 0 0 0;
                 2 2 2 2;
                -2 -2 -2 -2];

        idx = 1;
        for c = 1:C
            X(idx:idx+N_per-1, :) = randn(N_per, d) + means(c, :);
            y_numeric(idx:idx+N_per-1) = c;
            idx = idx + N_per;
        end
    end

    N = size(X, 1);
    d = size(X, 2);
    idx = randperm(N);
    Ntrain = round(0.7 * N);
    train_idx = idx(1:Ntrain);
    test_idx  = idx(Ntrain+1:end);

    Xtrain = X(train_idx, :);
    ytrain = y_numeric(train_idx);
    Xtest  = X(test_idx, :);
    ytest  = y_numeric(test_idx);

    mu = mean(Xtrain, 1);
    sig = std(Xtrain, 0, 1);
    sig(sig == 0) = 1;
    Xtrain = (Xtrain - mu) ./ sig;
    Xtest  = (Xtest  - mu) ./ sig;

    Cdim = max(y_numeric);
    Ytrain_onehot = zeros(Ntrain, Cdim);
    for i = 1:Ntrain
        Ytrain_onehot(i, ytrain(i)) = 1;
    end

    W_dense = (Xtrain \ Ytrain_onehot).';  
    [Cdim, d] = size(W_dense);

    Ntest = size(Xtest, 1);
    Xtest_enc = cell(Ntest, 1);
    for i = 1:Ntest
        x = Xtest(i, :).';          
        Xtest_enc{i} = encrypt_vector(x);
    end

    dense_correct = 0;
    for i = 1:Ntest
        scores_plain = W_dense * Xtest(i, :)';   % Cdim x 1
        [~, pred_class] = max(scores_plain);
        if pred_class == ytest(i)
            dense_correct = dense_correct + 1;
        end
    end
    dense_acc = dense_correct / Ntest;

    patterns  = {'random', 'block', 'band', 'rowcol'};
    densities = [0.1, 0.25, 0.4, 0.6, 0.8];

    idxRes = 1;
    results = struct('pattern', {}, 'density', {}, ...
                 'adds', {}, 'muls', {}, ...
                 'accuracy', {}, 'nnz', {}, ...
                 'actual_density', {}, ...
                 'runtime', {}, 'time_per_sample', {}, ...
                 'dense_accuracy', {});



    for p = 1:numel(patterns)
        pattern = patterns{p};

        for d_i = 1:numel(densities)
            density = densities(d_i);

            mask = build_pattern_mask(Cdim, d, pattern, density);
            W_sparse = W_dense .* mask;
            actual_density = nnz(W_sparse) / numel(W_sparse);

            cost_tracker('reset');
            correct = 0;

            tStart = tic;  

            for i = 1:Ntest
                x_enc = Xtest_enc{i};
                scores_enc = matvec(W_sparse, x_enc);
                scores = decrypt_vector(scores_enc);

                [~, pred_class] = max(scores);
                if pred_class == ytest(i)
                    correct = correct + 1;
                end
            end

            elapsed = toc(tStart);  

            stats = cost_tracker('get');
            acc = correct / Ntest;

            results(idxRes).pattern         = pattern;
            results(idxRes).density         = density;
            results(idxRes).adds            = stats.adds;
            results(idxRes).muls            = stats.muls;
            results(idxRes).accuracy        = acc;
            results(idxRes).nnz             = nnz(W_sparse);
            results(idxRes).actual_density  = actual_density;
            results(idxRes).runtime         = elapsed;
            results(idxRes).time_per_sample = elapsed / Ntest;
            results(idxRes).dense_accuracy  = dense_acc;


            idxRes = idxRes + 1;
        end
    end
end
