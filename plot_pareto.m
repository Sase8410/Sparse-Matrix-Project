function plot_pareto(results, cost_field)
    if nargin < 2
        cost_field = 'adds';  
    end

    patterns = unique(string({results.pattern}));

    figure;
    hold on;
    for p = 1:numel(patterns)
        pat = patterns(p);
        idx = string({results.pattern}) == pat;

        cost = [results(idx).(cost_field)];
        acc  = [results(idx).accuracy];

        plot(cost, acc, '-o', 'DisplayName', pat);
    end
    xlabel(['Encrypted ', cost_field]);
    ylabel('Classification accuracy');
    title(['Accuracy vs ', cost_field, ' (Pareto tradeoff)']);
    legend('Location','best');
    grid on;
end
