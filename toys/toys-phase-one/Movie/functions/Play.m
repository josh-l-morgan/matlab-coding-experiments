function[]=Play(varargin)
if nargin>0
    Movie=varargin(1)
    if isstruct(Movie)
        if isfield(Movie,'cdata')
        Movie=Movie.cdata;
        end
    end
    
    for i=1:size(Movie,2)
        image(Movie(i)),pause(.001)
    end

else
    'No movie provided'
end
