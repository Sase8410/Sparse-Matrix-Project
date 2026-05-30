function results = run_sparse_exp(dataset)
    rng(1);

    switch lower(dataset)
        case 'iris'
            [X, y_numeric] = load_iris_data();
        case 'wine'
            [X, y_numeric] = load_wine_data();
        case {'breast','breast_cancer','cancer'}
            [X, y_numeric] = load_breast_cancer_data();
        case 'mnist'
            [X, y_numeric] = load_mnist_small();
        otherwise
            error('Unknown dataset "%s". Use iris, wine, breast, or mnist.', dataset);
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
    dense_correct = 0;
    for i = 1:Ntest
        scores_plain = W_dense * Xtest(i, :)';
        [~, pred_class] = max(scores_plain);
        if pred_class == ytest(i)
            dense_correct = dense_correct + 1;
        end
    end
    dense_acc = dense_correct / Ntest;

    Xtest_enc = cell(Ntest, 1);
    for i = 1:Ntest
        x = Xtest(i, :).';
        Xtest_enc{i} = encrypt_vector(x);
    end

    patterns  = {'random', 'block', 'band', 'rowcol'};
    densities = [0.1, 0.25, 0.4, 0.6, 0.8];

    idxRes = 1;
    results = struct('pattern', {}, 'density', {}, ...
                     'adds', {}, 'muls', {}, ...
                     'accuracy', {}, 'nnz', {}, ...
                     'actual_density', {}, ...
                     'runtime', {}, 'time_per_sample', {}, ...
                     'dense_accuracy', {}, 'dataset', {});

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
            results(idxRes).dataset         = lower(dataset);

            idxRes = idxRes + 1;
        end
    end
end

function [X, y_numeric] = load_iris_data()
    if ~isfile('iris.csv')
        error('iris.csv not found in current folder.');
    end

    T = readtable('iris.csv');
    X = table2array(T(:,1:4));

    species = string(T.species);
    classes = unique(species);
    C = numel(classes);

    y_numeric = zeros(numel(species), 1);
    for c = 1:C
        y_numeric(species == classes(c)) = c;
    end
end

function [X, y_numeric] = load_wine_data()
    if isfile('wine.csv')
        T = readtable('wine.csv');
        y_numeric = T{:,1};
        X = T{:,2:end};
        return;
    end

    if isfile('wine.data')
        T = readtable('wine.data', 'FileType','text', 'ReadVariableNames',false);
        y_numeric = T{:,1};
        X = T{:,2:end};
        return;
    end

    if isfile('wine.zip')
        unzip('wine.zip');
        if isfile('wine.data')
            T = readtable('wine.data', 'FileType','text', 'ReadVariableNames',false);
            y_numeric = T{:,1};
            X = T{:,2:end};
            return;
        end
        if isfile('wine.csv')
            T = readtable('wine.csv');
            y_numeric = T{:,1};
            X = T{:,2:end};
            return;
        end
    end

    error('Wine dataset not found. Place wine.csv, wine.data, or wine.zip in the current folder.');
end

function [X, y_numeric] = load_breast_cancer_data()
    if ~isfile('breast_cancer.csv')
        error('breast_cancer.csv not found in current folder.');
    end

    T = readtable('breast_cancer.csv', 'VariableNamingRule','preserve');
    T = rmmissing(T);

    y_raw = T{:,1};
    if ~isnumeric(y_raw)
        error('First column is not numeric; cannot use as binary label.');
    end

    y_raw = double(y_raw);
    u = unique(y_raw);

    if ~all(ismember(u, [0 1]))
        if numel(u) == 2
            y_raw = y_raw == max(u);
        else
            error('Label column is not binary (0/1).');
        end
    end

    y_numeric = zeros(height(T),1);
    y_numeric(y_raw == 0) = 1;
    y_numeric(y_raw == 1) = 2;

    X = table2array(T(:,2:end));
end

function [X, y_numeric] = load_mnist_small()
    if ~isfile('mnist-original.mat')
        error('mnist-original.mat not found in current folder.');
    end

    load mnist-original.mat

    Nall = numel(label);
    Nsmall = min(1000, Nall);

    idx = randperm(Nall, Nsmall);

    X = double(data(:, idx)).';
    X = X / 255;

    y_numeric = double(label(idx)) + 1;
end
