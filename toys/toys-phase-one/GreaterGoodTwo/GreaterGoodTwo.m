

fsize=100;
num=100;
walk=2;
incomeTax=.3;

brighten=3;

wealth=rand(num,1);
pos=fix(rand(num,2)*fsize)+1;
field=zeros(fsize);

for i = 1:num
    while 1
        RanRat=rand(1,3);
        if (min(RanRat)< .2) & max(RanRat)>.8
            Rats(i,:)=RanRat;
            break
        end
    end
end

for m = 1 : 1000
    StartW=wealth;
    mov=fix(rand(num,2)*(walk *2 +1))-walk;

    pos=pos+mov;
    pos(pos<1)=pos(pos<1)+fsize;
    pos(pos>fsize)=pos(pos>fsize)-fsize;

    cmap(2:num+1,:)=Rats.*[wealth wealth wealth]*brighten;
    cmap(cmap>1)=1;
    colormap(cmap);

    posi=sub2ind([fsize fsize],pos(:,1),pos(:,2));
    field=field*0;
    field(posi)=(1:num)+1;
    subplot(2,1,1)
    image(field),pause(.01)
    
    posis=sort(posi);
    posid=posis(1:num-1)-posis(2:num);
    hits=unique(posis(find(posid==0))); %% indexes

    for h = 1: length(hits)
        hit=find(posi==hits(h)); %% get num
        %% sell
        Pow=wealth(hit);
        maxPow=max(Pow);
        if maxPow>0
        Win=find(Pow==maxPow,1);
        Shift=(Pow-maxPow)./Pow;
        Shift(Shift<-1)=-1;
        Shift=Shift.*Pow;
        wealth(hit)=wealth(hit)+Shift;
        wealth(hit(Win))=wealth(hit(Win))-sum(Shift);
        if sum((isnan(wealth)))
            'damn',pause
        end
        end
    end
    
    subplot(2,1,2)
    hist(wealth,min(wealth):.1:max(wealth))

    %% tax
    income=wealth-StartW;
    income(income<0)=0;
    Itax=income*incomeTax;
    wealth=wealth-Itax;
    Revenue=sum(Itax);
    if Revenue>0
    Low=wealth-mean(wealth);
    Low(Low>0)=0;
    Low=abs(Low);
    sumLow=sum(Low);
    Welfare=Low*(Revenue/sumLow);
    wealth=wealth+Welfare;
    end
    
end





