function[]=PlayBW(varargin)
if nargin>0
    Movie=varargin(1)
    if isstruct(Movie)
        if isfield(Movie,'cdata')
        Movie=Movie.cdata;
        end
    end
    
    
    for i=1:Msize
        image(Movie(:,:,i)),pause(.001)
    end

else
    'No movie provided'
end
