function W = generate_sparse_weight(m, n, pattern, density, opts)
    if nargin < 5
        opts = struct();
    end

    switch lower(pattern)
        case 'random'
            if density <= 0 || density > 1
                error('Density must be in (0, 1].');
            end
            W = sprand(m, n, density);
            W = full(W);

        case 'block'
            if ~isfield(opts, 'blockRows')
                approxBlockSize = sqrt(density * m * n);
                opts.blockRows = max(1, round(min(m, approxBlockSize)));
            end
            if ~isfield(opts, 'blockCols')
                approxBlockSize = sqrt(density * m * n);
                opts.blockCols = max(1, round(min(n, approxBlockSize)));
            end

            W = zeros(m, n);
            r_end = opts.blockRows;
            c_end = opts.blockCols;
            W(1:r_end, 1:c_end) = rand(r_end, c_end);

        case 'band'
            if ~isfield(opts, 'bandwidth')
                bw = max(0, round((density * n) / 2)); 
                opts.bandwidth = min([bw, m-1, n-1]);
            end

            bw = opts.bandwidth;
            diags = -bw:bw;

            data = cell(numel(diags), 1);
            for k = 1:numel(diags)
                data{k} = rand(max(m,n), 1); 
            end
            W = spdiags(cell2mat(data), diags, m, n);
            W = full(W);

        case 'rowcol'
            if ~isfield(opts, 'numDenseRows')
                opts.numDenseRows = max(1, round(density * m)); 
            end
            if ~isfield(opts, 'numDenseCols')
                opts.numDenseCols = max(1, round(density * n)); 
            end

            W = zeros(m, n);

            if opts.numDenseRows > 0
                denseRows = randperm(m, min(opts.numDenseRows, m));
                for r = denseRows
                    W(r, :) = rand(1, n);
                end
            end

            if opts.numDenseCols > 0
                denseCols = randperm(n, min(opts.numDenseCols, n));
                for c = denseCols
                    W(:, c) = rand(m, 1);
                end
            end

        otherwise
            error('Unknown pattern "%s". Use random | block | band | rowcol.', pattern);
    end
end