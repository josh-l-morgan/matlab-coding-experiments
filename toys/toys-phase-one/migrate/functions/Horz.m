function[horz, horzfield] = Horz(HorNum, field)
%%Distribute given number of photreceptors across field

horzfield=field(:,:,1); %Create field for photoreceptors
[y x z ] = size(field); % get field size

%% initial Distribution
for i=1:HorNum
   horz(i,1)=fix(rand*y)+1;
   horz(i,2)=fix(rand*x)+1;
   horzfield(horz(i,1),horz(i,2))=horzfield(horz(i,1),horz(i,2))+1;
end


%Round terminals
for i = 1:size(horz,1)
    [prY prX]=find(horzfield>=0); %make list of positions
    prD=sqrt((prY-horz(i,1)).^2+(prX-horz(i,2)).^2); %make list of distances
    for d=1:4
        Fill=find(prD<d);
        horzfield(Fill)=horzfield(Fill)+1;
    end
end
horzfield(horzfield>0)=horzfield(horzfield>0)+3;