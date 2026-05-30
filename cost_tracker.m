function stats = cost_tracker(action, n)

    persistent add_count mul_count

    if isempty(add_count)
        add_count = 0;
    end
    if isempty(mul_count)
        mul_count = 0;
    end

    if nargin < 2
        n = 0;
    end

    switch action
        case 'reset'
            add_count = 0;
            mul_count = 0;

        case 'add'
            add_count = add_count + n;

        case 'mul'
            mul_count = mul_count + n;

        case 'get'
            % do nothing

        otherwise
            error('cost_tracker:UnknownAction', 'Unknown action: %s', action);
    end

    stats.adds = add_count;
    stats.muls = mul_count;
end
