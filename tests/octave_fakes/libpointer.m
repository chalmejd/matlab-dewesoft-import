classdef libpointer < handle
    properties
        Value
    end
    methods
        function p = libpointer(~, value)
            p.Value = value;
        end
    end
end
