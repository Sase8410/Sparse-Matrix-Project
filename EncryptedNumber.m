classdef EncryptedNumber
    properties(Access = private)
        storedValue double
    end

    methods
        function obj = EncryptedNumber(v)
            if nargin == 0
                obj.storedValue = 0.0;
            else
                validateattributes(v, {'numeric'}, {'scalar', 'real', 'finite'}, 'EncryptedNumber', 'v');
                obj.storedValue = double(v);
            end
        end

        function c = plus(a, b)
            [av, bv] = EncryptedNumber.getScalars(a, b, 'plus');
            cost_tracker('add', 1);
            c = EncryptedNumber(av + bv);
        end

        function c = minus(a, b)
            [av, bv] = EncryptedNumber.getScalars(a, b, 'minus');
            cost_tracker('add', 1);
            c = EncryptedNumber(av - bv);
        end

        function c = mtimes(a, b)
            [av, bv] = EncryptedNumber.getScalars(a, b, 'mtimes');
            cost_tracker('mul', 1);
            c = EncryptedNumber(av * bv);
        end

        function c = uminus(a)
            [av, ~] = EncryptedNumber.getScalars(a, 0, 'uminus');
            cost_tracker('mul', 1);
            c = EncryptedNumber(-av);
        end

        function y = double(a)
            if ~isa(a, 'EncryptedNumber')
                error('EncryptedNumber:double', ...
                      'double() only defined for EncryptedNumber objects.');
            end

            if numel(a) == 1
                y = a.storedValue;
            else
                y = arrayfun(@(z) z.storedValue, a);
                y = reshape(y, size(a));
            end
        end

        function disp(a)
            if isempty(a)
                fprintf('EncryptedNumber empty %s array\n', mat2str(size(a)));
                return;
            end

            vals = double(a);
            sz = size(a);

            if numel(a) == 1
                fprintf('EncryptedNumber scalar:\n');
                fprintf('  Enc(%g)\n', vals);
            else
                fprintf('EncryptedNumber %s array:\n', mat2str(sz));
                disp(vals);
            end
        end
    end

    methods (Static, Access = private)
        function [av, bv] = getScalars(a, b, opname)
            if ~isscalar(a) || ~isscalar(b)
                error('EncryptedNumber:%s:NonScalar', opname, ...
                    ['Operation %s currently only supports scalar-scalar ', ...
                     'operands. Use loops or helper functions for ', ...
                     'vector/matrix operations.'], opname);
            end

            if isa(a, 'EncryptedNumber')
                av = a.storedValue;
            elseif isnumeric(a)
                validateattributes(a, {'numeric'}, {'scalar','real','finite'}, ...
                    'EncryptedNumber', 'left operand');
                av = double(a);
            else
                error('EncryptedNumber:%s:InvalidLeftOperand', opname, ...
                    'Unsupported left operand type: %s', class(a));
            end

            if isa(b, 'EncryptedNumber')
                bv = b.storedValue;
            elseif isnumeric(b)
                validateattributes(b, {'numeric'}, {'scalar','real','finite'}, ...
                    'EncryptedNumber', 'right operand');
                bv = double(b);
            else
                error('EncryptedNumber:%s:InvalidRightOperand', opname, ...
                    'Unsupported right operand type: %s', class(b));
            end
        end
    end
end