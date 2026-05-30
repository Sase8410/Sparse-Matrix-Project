function run_all_plots()
    close all; clc;

    outdir = fullfile(pwd, "figures");
    if ~exist(outdir, "dir")
        mkdir(outdir);
    end

    datasets = ["iris","wine","breast","mnist"];

    for k = 1:numel(datasets)
        ds = datasets(k);

        fprintf("\n=== Running dataset: %s ===\n", ds);
        results = run_sparse_exp(char(ds));

        save(fullfile(outdir, sprintf("%s_results.mat", ds)), "results");

        close all;
        plot_tradeoffs(results);
        save_tradeoff_figs(outdir, ds);

        close all;
        plot_pareto(results, "adds");
        save_current_fig(outdir, sprintf("%s_pareto_adds", ds));

        close all;
        plot_pareto(results, "muls");
        save_current_fig(outdir, sprintf("%s_pareto_muls", ds));

        close all;
    end

    fprintf("\nSaved all figures to: %s\n", outdir);
end

function save_tradeoff_figs(outdir, ds)
    figs = findall(0, "Type", "figure");
    for i = 1:numel(figs)
        f = figs(i);
        figure(f);

        ttl = "";
        ax = findall(f, "Type", "axes");
        if ~isempty(ax)
            ttlObj = get(ax(1), "Title");
            if isstruct(ttlObj) && isfield(ttlObj, "String")
                ttl = string(ttlObj.String);
            elseif isgraphics(ttlObj)
                ttl = string(ttlObj.String);
            end
        end

        if contains(lower(ttl), "additions")
            name = sprintf("%s_adds", ds);
        elseif contains(lower(ttl), "multiplications")
            name = sprintf("%s_muls", ds);
        elseif contains(lower(ttl), "runtime")
            name = sprintf("%s_runtime", ds);
        elseif contains(lower(ttl), "accuracy")
            name = sprintf("%s_accuracy", ds);
        else
            name = sprintf("%s_tradeoff_%02d", ds, i);
        end

        save_current_fig(outdir, name);
    end
end

function save_current_fig(outdir, name)
    pdfpath = fullfile(outdir, name + ".pdf");
    pngpath = fullfile(outdir, name + ".png");

    exportgraphics(gcf, pdfpath, "ContentType", "vector");
    exportgraphics(gcf, pngpath, "Resolution", 300);
end
