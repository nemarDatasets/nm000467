function distance_tissuetype(path2output_matlab)

% compute distances between stimulation site and recording site (bipolar)
% dist(dip,elec). dip are already computed for the fwd problem, elec not.
subID = {'subj0','subj3','subj4'};

for s=1:3
    
    disp(['analysis for ',subID{s}, ', with id= ',num2str(s)])

%% load dipoles, electrodes

cd(path2output_matlab)

if s==3
    load dipole_pos_s4
    dipole_pos = dipole_pos_s4;
    clear dipole_pos_s4
       
    load elec_s4
    elec=elec_s4;
    clear elec_s4
    
    load measured_s4.mat
    montage_bip = measured_s4.montage_bip;   
    clear measured_s4
    
    load mesh_s4.mat
    mesh = mesh_s4;
    clear mesh_s4    
    
elseif s==2
    load dipole_pos_s3
    dipole_pos = dipole_pos_s3;
    clear dipole_pos_s3
    
    load elec_s3
    elec=elec_s3;
    clear elec_s3
    
    load measured_s3.mat
    montage_bip = measured_s3.montage_bip;   
    clear measured_s3   
    
    load mesh_s3.mat
    mesh = mesh_s3;
    clear mesh_s3    
elseif s==1
    load dipole_pos_s0
    dipole_pos = dipole_pos_s0;
    clear dipole_pos_s0
      
    load elec_s0
    elec=elec_s0;
    clear elec_s0
    
    load measured_s0.mat
    montage_bip = measured_s0.montage_bip;   
    clear measured_s0
    
    load mesh_s0.mat
    mesh = mesh_s0;
    clear mesh_s0
    
    
end
%% compute channel positions (midpoint between elec in bipolar montage)
chanpos = zeros(length(montage_bip.labelnew),3);

if s==1
    m9_idx = 73;
    elec.chanpos(m9_idx,:) = [];
elseif s==2
    
    meas_noref = erase(montage_bip.labelold,"-ref");
    sim_noref = elec.label;
    
    bb = ismember(sim_noref,meas_noref); %the one in meas that are in sim or not
    
    cc = sim_noref; %consider only the sim that are also in meas 
    cc = cc(bb);
    
    aa = ismember(meas_noref,cc); % the one in cc that are in meas or not

    dd = meas_noref; % consider only the meas that are also in cc
    dd = dd(aa);
    
    %now in cc and in dd there are the same labels, the order is not the
    %same
    [~, idx] = ismember(dd,cc); %idx is the sorting array to apply to tissue_elec
    
    elec.chanpos = elec.chanpos(bb,:); % first consider only the index in the intersection
    elec.chanpos = elec.chanpos(idx,:); % then sort them accordingly to channels    
    
    sorted_elec = cc(idx); %this is to check that the sorting/re-arranging worked fine  
    
    montage_bip.tra_orig = montage_bip.tra;
    % i modify also the montage transformation matrix
    montage_bip.tra = montage_bip.tra(:,bb);
    
end


tra = abs(montage_bip.tra)./2;
figure, imagesc(tra')

for i=1:3
    chanpos(:,i) = elec.chanpos(:,i)'*tra';
end

% by hand: mean(elec.chanpos(1:2,:))

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% compute distance
dist = zeros(length(dipole_pos),length(chanpos));

for d=1:length(dipole_pos)
    dip = repmat(dipole_pos(d,:),length(chanpos),1);
    dist(d,:) = sqrt(sum((dip-chanpos).^2,2));
end

%%
figure, histogram(dist,9)

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% compute tissue type

% find dipoles/electrodes outside brain
% how much csf has the electrode around (10 mm)?

%% compute centroids of the whole mesh

n_centr = size(mesh.hex,1);
centroids_all = zeros(n_centr,3);

for i=1:n_centr
    matr_help = zeros(8,3);
    for j=1:8
        matr_help(j,:) = mesh.pos(mesh.hex(i,j),:);
    end
    centroids_all(i,:) = mean(matr_help);
end

%% 

% tissuelabel: gray, white, csf, skull, scalp
closest = cell(length(chanpos),1);
csf_ratio = zeros(length(chanpos),1);
white_ratio = zeros(length(chanpos),1);
gray_ratio = zeros(length(chanpos),1);
skull_ratio = zeros(length(chanpos),1);
scalp_ratio = zeros(length(chanpos),1);

for e=1:length(chanpos)

distances_centroids = sqrt(sum(bsxfun(@minus, centroids_all, chanpos(e,:)).^2,2));

closest{e} = mesh.tissue(distances_centroids<10,:);
white_ratio(e) = 100*sum(closest{e}==2)/numel(closest{e});
gray_ratio(e) = 100*sum(closest{e}==1)/numel(closest{e});
csf_ratio(e) = 100*sum(closest{e}==3)/numel(closest{e});
skull_ratio(e) = 100*sum(closest{e}==4)/numel(closest{e});
scalp_ratio(e) = 100*sum(closest{e}==5)/numel(closest{e});

end


%%

cd(path2output_matlab)

if s==3
    dist_tissue_s4 = [];
    dist_tissue_s4.dist = dist;
    dist_tissue_s4.gray = gray_ratio;
    dist_tissue_s4.white = white_ratio;
    dist_tissue_s4.csf = csf_ratio;
    dist_tissue_s4.skull = skull_ratio;
    dist_tissue_s4.scalp = scalp_ratio;
    
    save dist_tissue_s4 dist_tissue_s4
    
elseif s==2
    
    dist_tissue_s3 = [];
    dist_tissue_s3.dist = dist;
    dist_tissue_s3.gray = gray_ratio;
    dist_tissue_s3.white = white_ratio;
    dist_tissue_s3.csf = csf_ratio;
    dist_tissue_s3.skull = skull_ratio;
    dist_tissue_s3.scalp = scalp_ratio;
    
    save dist_tissue_s3 dist_tissue_s3  
    
elseif s==1
    
    dist_tissue_s0 = [];
    dist_tissue_s0.dist = dist;
    dist_tissue_s0.gray = gray_ratio;
    dist_tissue_s0.white = white_ratio;
    dist_tissue_s0.csf = csf_ratio;
    dist_tissue_s0.skull = skull_ratio;
    dist_tissue_s0.scalp = scalp_ratio;
    
    save dist_tissue_s0 dist_tissue_s0
        
end
end
% end
%% help the boxplots
% clear
% clc
% %%
% load dist_tissue_s3
% load dist_tissue_s4
% load dist_tissue_s0

load nan_s0
load nan_s3
load nan_s4
%%

figure, histogram(dist_tissue_s0.dist,10)
figure, histogram(dist_tissue_s3.dist,10)
figure, histogram(dist_tissue_s4.dist,10)

%%
Mmax = max(max(max(dist_tissue_s0.dist)), max(max(dist_tissue_s3.dist)));
Mmax = max(Mmax, max(max(dist_tissue_s4.dist)));
%%
figure, histogram(dist_tissue_s0.csf,10)
figure, histogram(dist_tissue_s3.csf,10)
figure, histogram(dist_tissue_s4.csf,10)

%%
figure, histogram(dist_tissue_s0.white,7)
figure, histogram(dist_tissue_s3.white,10)
figure, histogram(dist_tissue_s4.white,10)

%%
figure, histogram(dist_tissue_s0.gray,10)
figure, histogram(dist_tissue_s3.gray,9)
figure, histogram(dist_tissue_s4.gray,10)

%%
figure, histogram(dist_tissue_s0.scalp,10)
figure, histogram(dist_tissue_s3.scalp,10)
figure, histogram(dist_tissue_s4.scalp,10)

%%
figure, histogram(dist_tissue_s0.skull,10)
figure, histogram(dist_tissue_s3.skull,10)
figure, histogram(dist_tissue_s4.skull,10)

%%

close all



%% here i bin the dist, csf and other compartments
for s=1:3
if s==1
    d = dist_tissue_s0.dist;
    dist1 = d<=5;
    dist2 = d>5 & d<=15;
    dist3 = d>15 & d<=25;
    dist4 = d>25 & d<=35;
    dist5 = d>35 & d<=45;
    dist6 = d>45 & d<=55;
    dist7 = d>55 & d<=65;
    dist8 = d>65 & d<=75;
    dist9 = d>75;


    figure, imagesc(dist2)

    dist_bin = dist1+2*dist2+3*dist3+4*dist4+5*dist5+6*dist6+7*dist7+8*dist8+9*dist9;
    figure, imagesc(dist_bin)
    
    %csf
    c_one = dist_tissue_s0.csf;
    c = repmat(c_one',size(dist_bin,1),1);
        
    c1 = c<=5;
    c2 = c>5 & c<=10;
    c3 = c>10 & c<=15;   
    c4 = c>15; 
    csf_bin = c1+2*c2+3*c3+4*c4;
    figure, imagesc(csf_bin)
    
    %gray
    g_one = dist_tissue_s0.gray;
    g = repmat(g_one',size(dist_bin,1),1);
        
    g1 = g<=10;
    g2 = g>10 & g<=20;
    g3 = g>20 & g<=30; 
    g4 = g>30 & g<=40; 
    g5 = g>40 & g<=50; 
    g6 = g>50 & g<=60; 
    g7 = g>60 & g<=70; 
    g8 = g>70 & g<=80; 
    g9 = g>80 & g<=90; 
    g10 = g>90;
    gray_bin = g1+2*g2+3*g3+4*g4+5*g5+6*g6+7*g7+7*g7+8*g8+9*g9+10*g10;
    figure, imagesc(gray_bin)    

    %white
    w_one = dist_tissue_s0.gray;
    w = repmat(w_one',size(dist_bin,1),1);
        
    w1 = w<=10;
    w2 = w>10 & w<=20;
    w3 = w>20 & w<=30; 
    w4 = w>30 & w<=40; 
    w5 = w>40 & w<=50; 
    w6 = w>50 & w<=60; 
    w7 = w>60 & w<=70; 
    w8 = w>70; 
    white_bin = w1+2*w2+3*w3+4*w4+5*w5+6*w6+7*w7+7*w7;
    figure, imagesc(white_bin)  
    
    %struct
    dt_bin_s0=[];
    dt_bin_s0.dist_bin = dist_bin(:);
    dt_bin_s0.dist_bin = dt_bin_s0.dist_bin(~nan_s0);

    dt_bin_s0.csf_bin = csf_bin(:);
    dt_bin_s0.csf_bin = dt_bin_s0.csf_bin(~nan_s0);
    
    dt_bin_s0.gray_bin = gray_bin(:);
    dt_bin_s0.gray_bin = dt_bin_s0.gray_bin(~nan_s0);
    
    dt_bin_s0.white_bin = white_bin(:);
    dt_bin_s0.white_bin = dt_bin_s0.white_bin(~nan_s0);   
    
    save dt_bin_s0 dt_bin_s0
    
elseif s==2
    d = dist_tissue_s3.dist;
    dist1 = d<=5;
    dist2 = d>5 & d<=15;
    dist3 = d>15 & d<=25;
    dist4 = d>25 & d<=35;
    dist5 = d>35 & d<=45;
    dist6 = d>45 & d<=55;
    dist7 = d>55 & d<=65;
    dist8 = d>65 & d<=75;
    dist9 = d>75 & d<=85;
    dist10 = d>85 & d<=95;
    dist11= d>95 & d<=105;
    dist12 = d>105;

    figure, imagesc(dist2)

    dist_bin = dist1+2*dist2+3*dist3+4*dist4+5*dist5+6*dist6+7*dist7+8*dist8+9*dist9+10*dist10+11*dist11...
        +12*dist12;
    figure, imagesc(dist_bin)    
    
    %csf
    c_one = dist_tissue_s3.csf;
    c = repmat(c_one',size(dist_bin,1),1);
    c1 = c<=5;
    c2 = c>5 & c<=10;
    c3 = c>10 & c<=15;   
    c4 = c>15 & c<=20;
    c5 = c>20 & c<=25;
    c6 = c>25 & c<=30;
    c7 = c>30 & c<=35;
    c8 = c>35;
    
    csf_bin = c1+2*c2+3*c3+4*c4+5*c5+6*c6+7*c7+8*c8;
    figure, imagesc(csf_bin)
    
    %gray
    g_one = dist_tissue_s3.gray;
    g = repmat(g_one',size(dist_bin,1),1);
        
    g1 = g<=10;
    g2 = g>10 & g<=20;
    g3 = g>20 & g<=30; 
    g4 = g>30 & g<=40; 
    g5 = g>40 & g<=50; 
    g6 = g>50 & g<=60; 
    g7 = g>60 & g<=70; 
    g8 = g>70 & g<=80; 
    g9 = g>80;
    
    gray_bin = g1+2*g2+3*g3+4*g4+5*g5+6*g6+7*g7+7*g7+8*g8+9*g9;
    figure, imagesc(gray_bin)    
    
    %white
    w_one = dist_tissue_s3.gray;
    w = repmat(w_one',size(dist_bin,1),1);
        
    w1 = w<=10;
    w2 = w>10 & w<=20;
    w3 = w>20 & w<=30; 
    w4 = w>30 & w<=40; 
    w5 = w>40 & w<=50; 
    w6 = w>50 & w<=60; 
    w7 = w>60 & w<=70; 
    w8 = w>70;
    white_bin = w1+2*w2+3*w3+4*w4+5*w5+6*w6+7*w7+7*w7;
    figure, imagesc(white_bin)  
    
    %struct
    dt_bin_s3=[];
    dt_bin_s3.dist_bin = dist_bin(:);
    dt_bin_s3.dist_bin = dt_bin_s3.dist_bin(~nan_s3);
    
    dt_bin_s3.csf_bin = csf_bin(:);
    dt_bin_s3.csf_bin = dt_bin_s3.csf_bin(~nan_s3);
        
    dt_bin_s3.gray_bin = gray_bin(:);
    dt_bin_s3.gray_bin = dt_bin_s3.gray_bin(~nan_s3);
    
    dt_bin_s3.white_bin = white_bin(:);
    dt_bin_s3.white_bin = dt_bin_s3.white_bin(~nan_s3);  
    
    save dt_bin_s3 dt_bin_s3
    
elseif s==3
    d = dist_tissue_s4.dist;
    dist1 = d<=5;
    dist2 = d>5 & d<=15;
    dist3 = d>15 & d<=25;
    dist4 = d>25 & d<=35;
    dist5 = d>35 & d<=45;
    dist6 = d>45 & d<=55;
    dist7 = d>55 & d<=65;
    dist8 = d>65 & d<=75;
    dist9 = d>75 & d<=85;
    dist10 = d>85 & d<=95;
    dist11= d>95 & d<=105;
    dist12= d>105 & d<=115;
    dist13= d>115 & d<=125;
    dist14= d>125 & d<=135;
    dist15= d>135;
    
    figure, imagesc(dist2)

    dist_bin = dist1+2*dist2+3*dist3+4*dist4+5*dist5+6*dist6+7*dist7+8*dist8+9*dist9+10*dist10+11*dist11...
        +12*dist12+13*dist13+14*dist14+15*dist15;
    figure, imagesc(dist_bin)
    
    %csf
    c_one = dist_tissue_s4.csf;
    c = repmat(c_one',size(dist_bin,1),1);
    c1 = c<=5;
    c2 = c>5 & c<=10;
    c3 = c>10 & c<=15;   
    c4 = c>15 & c<=20;
    c5 = c>20 & c<=25;
    c6 = c>25 & c<=30;
    c7 = c>30 & c<=35;
    c8 = c>35 & c<=40;
    c9 = c>40 & c<=45;
    c10 = c>45;
   
    
    csf_bin = c1+2*c2+3*c3+4*c4+5*c5+6*c6+7*c7+8*c8+9*c9+10*c10;
    figure, imagesc(csf_bin)
    
    %gray
    g_one = dist_tissue_s4.gray;
    g = repmat(g_one',size(dist_bin,1),1);
        
    g1 = g<=10;
    g2 = g>10 & g<=20;
    g3 = g>20 & g<=30; 
    g4 = g>30 & g<=40; 
    g5 = g>40 & g<=50; 
    g6 = g>50 & g<=60; 
    g7 = g>60 & g<=70; 
    g8 = g>70 & g<=80; 
    g9 = g>80;
    gray_bin = g1+2*g2+3*g3+4*g4+5*g5+6*g6+7*g7+7*g7+8*g8+9*g9;
    figure, imagesc(gray_bin)    
    
    %white
    w_one = dist_tissue_s4.gray;
    w = repmat(w_one',size(dist_bin,1),1);
        
    w1 = w<=10;
    w2 = w>10 & w<=20;
    w3 = w>20 & w<=30; 
    w4 = w>30 & w<=40; 
    w5 = w>40 & w<=50; 
    w6 = w>50 & w<=60; 
    w7 = w>60 & w<=70; 
    w8 = w>70;
    white_bin = w1+2*w2+3*w3+4*w4+5*w5+6*w6+7*w7+7*w7+8*w8;
    figure, imagesc(white_bin)  
    
    %struct
    dt_bin_s4=[];
    dt_bin_s4.dist_bin = dist_bin(:);
    dt_bin_s4.dist_bin = dt_bin_s4.dist_bin(~nan_s4);
    
    dt_bin_s4.csf_bin = csf_bin(:);
    dt_bin_s4.csf_bin = dt_bin_s4.csf_bin(~nan_s4);
    
    dt_bin_s4.gray_bin = gray_bin(:);
    dt_bin_s4.gray_bin = dt_bin_s4.gray_bin(~nan_s4);
    
    dt_bin_s4.white_bin = white_bin(:);
    dt_bin_s4.white_bin = dt_bin_s4.white_bin(~nan_s4);  
    
    save dt_bin_s4 dt_bin_s4
    
end
end

%%

figure, histogram(dist_tissue_s0.csf,10)
figure, histogram(dist_tissue_s3.csf,10)
figure, histogram(dist_tissue_s4.csf,10)

figure, histogram(dist_tissue_s0.white,10)
figure, histogram(dist_tissue_s3.white,10)
figure, histogram(dist_tissue_s4.white,10)

figure, histogram(dist_tissue_s0.skull,10)
figure, histogram(dist_tissue_s3.skull,10)
figure, histogram(dist_tissue_s4.skull,10)
end

