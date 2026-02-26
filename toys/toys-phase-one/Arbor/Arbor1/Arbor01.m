%% Create arbor
'start'
colormap gray
clear field fieldmax

%field dimensions
area=10;
depthsize=10;
%Cell variables
probnew=.8;


%Create field
field=zeros(area,area,depthsize);
field(area/2,area/2,:)=1;
 
%Grow
x=area/2; y=area/2; %specify axial process to begin with
for z=1:depthsize %scan depth
    if field(x,y,z)>0  %if cell
         if rand>probnew
            field(x,y,z)=2;           
        end %iff probnew
    end %if cell
end %scan depth

%Image field (max intensity projection)
fieldmax=max(field,[],1);
fieldmax=shiftdim(fieldmax,1);
image(fieldmax'*30)

'stop'
