classdef fake_table
    % Just enough of a MATLAB table for dw_data_reader.m and main.m
    properties
        s
    end
    methods
        function t = fake_table(s)
            for f = fieldnames(s)'
                values = {s.(f{1})}.';
                if any(strcmp(f{1}, {'color'}))
                    values = vertcat(values{:});
                end
                t.s.(f{1}) = values;
            end
        end
        function n = height(t)
            n = numel(t.s.name);
        end
        function out = subsref(t, r)
            if strcmp(r(1).type, '()') % t(:, names): keep every column
                out = t;
                return
            end
            out = t.s.(r(1).subs);
            if numel(r) > 1
                out = subsref(out, r(2:end));
            end
        end
        function t = subsasgn(t, r, value)
            t.s.(r(1).subs) = value;
        end
    end
end
