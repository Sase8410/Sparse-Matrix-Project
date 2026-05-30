function plot_tradeoffs(results)

    patterns = unique(string({results.pattern}));

    figure;
    hold on;
    for p = 1:numel(patterns)
        pat = patterns(p);
        idx = string({results.pattern}) == pat;
        dens = [results(idx).density];
        adds = [results(idx).adds];

        [dens_sorted, ord] = sort(dens);
        adds_sorted = adds(ord);

        plot(dens_sorted, adds_sorted, '-o', 'DisplayName', pat);
    end
    xlabel('Density (fraction non-zero)');
    ylabel('Encrypted additions');
    title('Encrypted additions vs density');
    legend('Location','best');
    grid on;

    figure;
    hold on;
    for p = 1:numel(patterns)
        pat = patterns(p);
        idx = string({results.pattern}) == pat;
        dens = [results(idx).density];
        muls = [results(idx).muls];

        [dens_sorted, ord] = sort(dens);
        muls_sorted = muls(ord);

        plot(dens_sorted, muls_sorted, '-o', 'DisplayName', pat);
    end
    xlabel('Density (fraction non-zero)');
    ylabel('Encrypted multiplications');
    title('Encrypted multiplications vs density');
    legend('Location','best');
    grid on;

    if isfield(results, 'runtime')
        figure;
        hold on;
        for p = 1:numel(patterns)
            pat = patterns(p);
            idx = string({results.pattern}) == pat;
            dens = [results(idx).density];
            rt   = [results(idx).runtime];

            [dens_sorted, ord] = sort(dens);
            rt_sorted = rt(ord);

            plot(dens_sorted, rt_sorted, '-o', 'DisplayName', pat);
        end
        xlabel('Density (fraction non-zero)');
        ylabel('Runtime (s)');
        title('Runtime vs density (encrypted inference)');
        legend('Location','best');
        grid on;
    end

    if isfield(results, 'accuracy')
        figure;
        hold on;
        for p = 1:numel(patterns)
            pat = patterns(p);
            idx = string({results.pattern}) == pat;
            dens = [results(idx).density];
            acc  = [results(idx).accuracy];

            [dens_sorted, ord] = sort(dens);
            acc_sorted = acc(ord);

            plot(dens_sorted, acc_sorted, '-o', 'DisplayName', pat);
        end
        xlabel('Density (fraction non-zero)');
        ylabel('Classification accuracy');
        title('Accuracy vs density (real dataset)');
        legend('Location','best');
        ylim([0 1]);
        grid on;

        if isfield(results, 'dense_accuracy')
            dense_acc = results(1).dense_accuracy;
            yline(dense_acc, '--k', 'Dense baseline', ...
                  'LabelHorizontalAlignment','left');
        end
    end

    if isfield(results, 'mse')
        figure;
        hold on;
        for p = 1:numel(patterns)
            pat = patterns(p);
            idx = string({results.pattern}) == pat;
            dens = [results(idx).density];
            mse_vals = [results(idx).mse];

            [dens_sorted, ord] = sort(dens);
            mse_sorted = mse_vals(ord);

            plot(dens_sorted, mse_sorted, '-o', 'DisplayName', pat);
        end
        xlabel('Density (fraction non-zero)');
        ylabel('MSE (encrypted vs plaintext output)');
        title('Accuracy proxy (MSE) vs density');
        legend('Location','best');
        grid on;
    end
end
