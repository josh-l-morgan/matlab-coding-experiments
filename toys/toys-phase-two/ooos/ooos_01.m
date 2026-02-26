function[] = oops()

fsize = 200;
numP = 20;
reps = 100;

for p = 1:numP
        b(p) = makePerson;
end
by = rand(numP,1) * fsize;
bx = rand(numP,1) * fsize;


for r = 1:reps
    
    Dy = by - by';
    Dx = bx - bx';
    D = sqrt(Dy.^2 + Dx.^2);

    for p = 1:numP
        Dp = D(:,p);
        

    end


end



function[bNew] = makePerson
bNew = getBlankB;
bNew.type = 1;
bNew.form.fa = ceil(rand*10);
bNew.form.ti = ceil(rand*10);
bNew.form.as = ceil(rand*10);
bNew.gn = ceil(rand*2);
bNew.pref.m = ceil(rand*10);
bNew.pref.f = ceil(rand*10);
bNew.pref.fa = ceil(rand*10);
bNew.pref.ti = ceil(rand*10);
bNew.pref.as = ceil(rand*10);
bNew.att.st = ceil(rand*10);
bNew.att.de = ceil(rand*10);
bNew.att.sp = ceil(rand*10);
bNew.att.pe = ceil(rand*10);
bNew.skl.fi = ceil(rand*2);
bNew.skl.hi = ceil(rand*2);

if bNew.gn == 1
    bNew.att.st = ceil(rand*5);
end

function[bBlank] = getBlankB();
bBlank.id = 0;
bBlank.type = 0;
bBlank.form.fa = 0;
bBlank.form.ti = 0;
bBlank.form.as = 0;
bBlank.gn = 0;
bBlank.pref.m = 0;
bBlank.pref.f = 0;
bBlank.pref.fa = 0;
bBlank.pref.ti = 0;
bBlank.pref.as = 0;
bBlank.state.lu = 0;
bBlank.state.hu = 0;
bBlank.state.ti = 0;
bBlank.state.do = 0;
bBlank.att.st = 0;
bBlank.att.de = 0;
bBlank.att.sp = 0;
dBlank.att.pe = 0;
dBlank.skl.fi = 0;
dBlank.skl.hi = 0;





