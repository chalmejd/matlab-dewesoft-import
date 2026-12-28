function tf = contains(text, pattern)
tf = ~isempty(strfind(text, pattern));
end
