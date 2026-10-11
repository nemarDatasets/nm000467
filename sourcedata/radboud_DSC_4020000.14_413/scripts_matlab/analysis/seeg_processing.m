clc;
clear;
close all;
%% define path variables 
path2fieldtrip = 'path2fieldtrip';
path2repo = 'path2repo_validationSeeg';
path2output_matlab = [path2repo,'/output_matlab'];
path2data = [path2repo,'/data/'];
path2scripts_matlab = [path2repo,'/scripts_matlab'];
%%
% restoredefaultpath    
% maindir = pwd;        
% cd(path2fieldtrip) 
% addpath(pwd)
% ft_defaults
% cd(maindir)  

%% do i prefer like this?

cd(path2scripts_matlab)
addpath(path2fieldtrip)
ft_defaults;

%% select the id of the subject (s0 has id=1, s3 has id=2, s4 has id=3)
% and select if you want to visualize all figures (1) or not (0)
subID = {'subj0','subj3','subj4'};
s=2;
disp(['analysis for ',subID{s}, ', with id= ',num2str(s)])
show_fig = 0;
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% 1.0: load the bids seeg data

cfg = [];
cfg.dataset =  [path2bids, subID{s},'/ieeg/', subID{s},'_ieeg.eeg'];
data_bids = ft_preprocessing(cfg);

%% load the events: i need ancath label start, time start, time stop

fid = fopen([path2bids, subID{s},'/ieeg/', subID{s},'_events.tsv']);
C = textscan(fid, '%f %f %s %s', 'HeaderLines', 1);
fclose(fid);

labelStart = C{3};
labelStop = C{4};

timeStart = C{1}; % in samples
timeStop = C{1}+C{2}-1;


ekg_idx = find(contains(data_bids.label,'EKG'));
dc_idx = find(contains(data_bids.label,'DC'));
%%
if show_fig 
cfg = [];
cfg.viewmode = 'vertical';
% cfg.channel = {'H''*'}; %subj4
cfg.channel = {'O*'}; %subj3 and subj0
% ft_databrowser(cfg, data_bids);
ft_databrowser(cfg, data_bids);
end
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% 1.1: define trials
% create trials without trialfun

nstim = length(labelStart);
trl=zeros(nstim,3);
pretrigger = 2;
posttrigger = 2;

for j =1:nstim
    idx = find(data_bids.time{1}>=timeStart(j) & data_bids.time{1}<=timeStop(j)); %in time (not idx)
    trl(j,:) = [idx(1)-pretrigger idx(end)+posttrigger pretrigger]; % [trlbegin trlend offset]; 
end

cfg = [];
cfg.dataset =  [path2bids, subID{s},'/ieeg/', subID{s},'_ieeg.eeg'];
cfg.trl = trl;

data_trl = ft_preprocessing(cfg);

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% 1.2: identify noisy channels/trials

%% visualize trials
if show_fig
cfg            = [];
cfg.viewmode   = 'vertical';
% cfg.channel = {'H''*'}; %subj4
cfg.channel = {'D*'}; %subj3
ft_databrowser(cfg, data_trl);
end

%% 1.2.a: use the DC01 channel to identify the intervals of the stimulations
locs_peaks = cell(nstim,1);

for tr=1:nstim
    
    y=data_trl.trial{tr}(dc_idx,:);
    y2 = y; 
    y2(y2<1e04)=NaN;
    t = data_trl.time{tr};
    TF = islocalmax(y2,'MinSeparation',1,'SamplePoints',t);
    figure, plot(t,y,t(TF),y(TF),'r*')
    locs_peaks{tr} = find(TF>0);

end

%% test: see if im getting the intervals that i expect (one around the peak, the other far off the peak)
close all
% tr = 2; ch = 164; %subj4
% tr = 1; ch = 8; %subj3
tr=4; ch=86; %subj0

locs = locs_peaks{tr};
nlocs = 4; % do it for one peak
offs_s = 1;
figure, plot((data_trl.trial{tr}(ch,:))),
hold on, plot(locs(nlocs)-offs_s, data_trl.trial{tr}(ch,locs(nlocs)-offs_s),'b*')
hold on, plot(locs(nlocs)+offs_s, data_trl.trial{tr}(ch,locs(nlocs)+offs_s),'b*')

offs_n1 = 100;
offs_n2 = 900;

hold on, plot(locs(nlocs), data_trl.trial{tr}(ch,locs(nlocs)),'r*')


hold on, plot(locs(nlocs)+offs_n1, data_trl.trial{tr}(ch,locs(nlocs)+offs_n1),'g*')
hold on, plot(locs(nlocs)+offs_n2, data_trl.trial{tr}(ch,locs(nlocs)+offs_n2),'g*')


%% 1.2.b: compute var noise in the interval after the DC peaks
% close all
var_noise = cell(nstim,1);
nCh = min(ekg_idx,dc_idx) - 1;
for tr=1:nstim
    locs = locs_peaks{tr};
    for ch=1:nCh
        for p=1:length(locs)-1 % last peak avoided (there might be not enough signal after it)
            var_noise{tr}(ch,p) = var(data_trl.trial{tr}(ch,locs(p)+offs_n1:locs(p)+offs_n2));
        end
    end
end

%% 1.2.c: compute the median of the variance of the noise, and the difference 
% between the median of the variance and the variance. set a threshold, 
% create masks of the excluded channels/trials (if the thrshold is
% exceeded) both for the variance and the median of the variance

diff_med = cell(nstim,1);
mmed = cell(nstim,1);
idx_remove_var = zeros(nstim,size(var_noise{1},1));
idx_remove_med = zeros(nstim,size(var_noise{1},1));

threshold = 10000;

% close all
for tr=1:nstim
    mask1 = var_noise{tr} > threshold;
    mmed{tr} = median(var_noise{tr});
    diff_med{tr} = var_noise{tr} - repmat(mmed{tr},nCh,1); 
    mask2 = diff_med{tr} > threshold;

    idx_remove_var(tr,:) = sum(mask1,2)';
    idx_remove_med(tr,:) = sum(mask2,2)';
end

figure, imagesc(idx_remove_var)
set(gca,'ytick',1:nstim); 
figure, imagesc(idx_remove_med)
set(gca,'ytick',1:nstim); 

%% 1.2.d: identify indices anode-cathode contacts and remove them
for tr=1:nstim
    idx_remove_var(tr, strcmp(data_trl.label,[labelStart{tr},'-ref'])) = 100;
    idx_remove_var(tr, strcmp(data_trl.label,[labelStop{tr},'-ref'])) = 100;
    idx_remove_med(tr, strcmp(data_trl.label,[labelStart{tr},'-ref'])) = 100;
    idx_remove_med(tr, strcmp(data_trl.label,[labelStop{tr},'-ref'])) = 100;
end

%% eliminate also the first neighbour contact to the anode-cathode
% FIXME: here it should eliminate the closest contact WITHIN each shaft!!!

for tr=1:nstim
    sta = find(strcmp(data_trl.label,[labelStart{tr},'-ref']));
    sto = find(strcmp(data_trl.label,[labelStop{tr},'-ref']));
    if ~isempty(sta) && ~isempty(sto)
        if sta > 1 && sto < nCh
            idx_remove_var(tr, sta-1) = 100;
            idx_remove_var(tr, sto+1) = 100;
            idx_remove_med(tr, sta-1) = 100;
            idx_remove_med(tr, sto+1) = 100;
        end
    end
end


%% 1.2.e: create binary masks (ones correspond to the ch/tr to reject)
bin_remove_var=idx_remove_var>0;
figure, imagesc(bin_remove_var)
set(gca,'ytick',1:nstim); 
title('remove var')

bin_remove_med=idx_remove_med>0;
figure, imagesc(bin_remove_med)
set(gca,'ytick',1:nstim); 
title('remove median')

%% some checking

[tri1, cha1] = find(bin_remove_var);
length(tri1)
[tri2, cha2] = find(bin_remove_med);
length(tri2)

figure, imagesc(bin_remove_var - bin_remove_med)
nnz(bin_remove_var - bin_remove_med)

% I notice that bin_remove_var is generally more conservative (I go on with this in the analysis)

%% visualize the tr x ch to reject
    close all
if show_fig
    for cc =1:100:length(cha2)
        figure, plot(data_trl.trial{tri2(cc)}(cha2(cc),:))
        title (sprintf('trial: %d, channel: %d, label:%s',tri2(cc), cha2(cc), data_trl.label{cha2(cc)}))
        % ylim([-5000 5000])
    end

    % visualize some of the tr x ch to reject
    for cc =1:10:length(cha1)
        figure, plot(data_trl.trial{tri1(cc)}(cha1(cc),:))
        title (sprintf('trial: %d, channel: %d, label:%s',tri1(cc), cha1(cc), data_trl.label{cha1(cc)}))
        % ylim([-500 500])
    end
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% 1.2.f: remove the signal from the skull and scalp


%% load electrodes

cd(path2output_matlab) 

if s==3
    
    load elec_s4
    elec=elec_s4;
    clear elec_s4
    
    load mesh_s4.mat
    mesh = mesh_s4;
    clear mesh_s4    
    
elseif s==2
    
    load elec_s3
    elec=elec_s3;
    clear elec_s3

    load mesh_s3.mat
    mesh = mesh_s3;
    clear mesh_s3    
elseif s==1
    
    load elec_s0
    elec=elec_s0;
    clear elec_s0
       
    load mesh_s0.mat
    mesh = mesh_s0;
    clear mesh_s0
    
    
end

%% compute the centroids of each mesh element
n_centr = size(mesh.hex,1);
centroids_all = zeros(n_centr,3);

for i=1:n_centr
    matr_help = zeros(8,3);
    for j=1:8
        matr_help(j,:) = mesh.pos(mesh.hex(i,j),:);
    end
    centroids_all(i,:) = mean(matr_help);
end
%% assign mesh idx to chanpos (electrodes) and assign a tissuelabel to each chanpos

tissue_elec = zeros(length(elec.chanpos),1);
for i=1:length(elec.chanpos)
    matrix_bar = repmat(elec.chanpos(i,:), length(centroids_all),1);
    nn = sqrt(sum((matrix_bar - centroids_all).^2,2));
    [fave, argmin] = min(nn);
    tissue_elec(i) = mesh.tissue(argmin);
end
%%
if s==1
    m9_idx = 73;
    tissue_elec(m9_idx) = [];
    
elseif s==2 % the goal is to re-arrange tissue_elec accordingly to data_trl
    
    meas_noref = erase(data_trl.label,"-ref");
    sim_noref = elec.label;
    
    bb = ismember(sim_noref,meas_noref); %the one in meas that are in sim or not
    
    cc = sim_noref; %consider only the sim that are also in meas 
    cc = cc(bb);
    
    aa = ismember(meas_noref,cc); % the one in cc that are in meas or not

    dd = meas_noref; % consider only the meas that are also in cc
    dd = dd(aa);
    
    %now in cc and in dd there are the same labels, the order is not the
    %same
    [tf, idx] = ismember(dd,cc); %idx is the sorting array to apply to tissue_elec
    
    tissue_elec = tissue_elec(bb); % first consider only the index in the intersection
    tissue_elec = tissue_elec(idx); % then sort them accordingly to channels    
    
    sorted_elec = cc(idx); %this is to check that the sorting/re-arranging worked fine
    
    
end

%%
iskull = find(strcmp(mesh.tissuelabel, 'skull' ));
iscalp = find(strcmp(mesh.tissuelabel, 'scalp' ));

bin_remove_var(:,tissue_elec==iscalp) = 1;
bin_remove_var(:,tissue_elec==iskull) = 1;

figure, imagesc(bin_remove_var)
set(gca,'ytick',1:nstim); 
title('remove var')


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% 1.3: signal filtering: baseline correction, high pass filter

cfg                = [];
cfg.hpfilter       = 'yes';        
cfg.hpfreq         = 10;           
cfg.demean         = 'yes';
cfg.baselinewindow = [-0.1 -0.02];    
data_pp            = ft_preprocessing(cfg,data_trl);


%% visualize a bit
% tr = 2; ch = 164; %subj4
% tr = 1; ch = 10; %subj3 and 0
if show_fig
tr=4; ch=84;
figure, plot((data_trl.trial{tr}(ch,:)), 'linewidth', 2) % + ones(size(data_bids.trial{4}(114,:)))*1500)
hold on, plot(data_pp.trial{tr}(ch,:), 'linewidth', 1), legend('no pp', 'pp')

%%
figure
subplot 211
plot((data_trl.trial{tr}(ch,:)), 'linewidth', 2)
subplot 212
plot(data_pp.trial{tr}(ch,:), 'linewidth', 2)

%%
figure
plot(data_pp.trial{tr}(ch,:), 'linewidth', 2)
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% 1.4: extract the peak.
% pre-step: compute the agmax of the signal (argla) and timeshift compared to the DC argmax

%% i check how many ones, twos and threes are in arga_clean at each trial
nofzero = zeros(nstim,41);
nofone = zeros(nstim,length(locs));
noftwo = zeros(nstim,length(locs));
nofthree = zeros(nstim,length(locs));
la = zeros(1,length(locs));

for tr=1:nstim
    locs = locs_peaks{tr};
    argla = zeros(1,length(locs));

for ch=1:nCh
    for p=1:length(locs) 
        [la(p),argla(ch,p)] = max(abs(data_pp.trial{tr}(ch,locs(p)-offs_s:locs(p)+offs_s)));
    end
end
    R = repmat(bin_remove_var(tr,:)',1,length(locs));
    argla_clean = argla.*(~R);
    for pp = 1:length(locs)
        nofzero(tr,pp) = sum(argla_clean(:,pp) == 0);
        nofone(tr,pp) = sum(argla_clean(:,pp) == 1);
        noftwo(tr,pp) = sum(argla_clean(:,pp) == 2);
        nofthree(tr,pp) = sum(argla_clean(:,pp) == 3);
    end

end

%% argmax is one, two or three?
A(:,:,1) = nofone;
A(:,:,2) = noftwo;
A(:,:,3) = nofthree;
dim = 3;
[M,I] = max(A,[],dim);

% figure, imagesc(I)
% i modify I so that only the actual number of peaks are considered
L = cellfun(@numel, locs_peaks);
Inew = I;
for l =1:nstim
Inew(l,L(l)+1:end) = NaN;
end
figure, imagesc(Inew)

%%
figure, plot(sum(Inew==1,2), 'linewidth', 2)
hold on, plot(sum(Inew==2,2),':', 'linewidth', 2)
hold on, plot(sum(Inew==3,2), 'linewidth', 2)
legend('shift backwards','no shift', 'shift forwards')
title(['subj with s=',num2str(s),', absolute values'])


%%
B = [sum(Inew==1,2) sum(Inew==2,2) sum(Inew==3,2)];
dim = 2;
[MM,II] = max(B,[],dim);

figure, plot(II)
%% extract the peaks

peaks_data = zeros(nstim,nCh);

for tr=1:nstim
        locs = locs_peaks{tr};
    if II(tr)==1
        s2p = locs-offs_s; %sample2pick backward
    elseif II(tr)==2
        s2p = locs; %sample2pick noshift
    elseif II(tr)==3
        s2p = locs+offs_s; %sample2pick forward
    end
        
    for ch=1:nCh
        sp=sign(data_pp.trial{tr}(ch,locs(1))); 
        peaks_data(tr,ch) = sp*mean(data_pp.trial{tr}(ch,s2p)); 
    end
end

figure, imagesc(peaks_data)
caxis([-50 50])
bwr = @(n)interp1([1 2 3], [0 0 1; 1 1 1; 1 0  0], linspace(1, 3, n), 'linear');
colormap(bwr(64));
title('peaks data')


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% 1.5: re-referencing in bipolar 
% this is done per subject manually

if s==3
    
    m_bip = [];
    m_bip.labelold = data_trl.label(1:175); % then they are not contiguous

    a = erase(strcat(data_trl.label(1:15),'-',data_trl.label(2:16)),"-ref");
    b = erase(strcat(data_trl.label(17:25,1),'-',data_trl.label(18:26,1)),"-ref");
    f = erase(strcat(data_trl.label(27:35,1),'-',data_trl.label(28:36,1)),"-ref");
    h = erase(strcat(data_trl.label(37:47,1),'-',data_trl.label(38:48,1)),"-ref");
    j = erase(strcat(data_trl.label(49:63,1),'-',data_trl.label(50:64,1)),"-ref");
    p = erase(strcat(data_trl.label(65:73,1),'-',data_trl.label(66:74,1)),"-ref");
    t = erase(strcat(data_trl.label(75:85,1),'-',data_trl.label(76:86,1)),"-ref");
    v = erase(strcat(data_trl.label(87:95,1),'-',data_trl.label(88:96,1)),"-ref");
    w = erase(strcat(data_trl.label(97:111,1),'-',data_trl.label(98:112,1)),"-ref");
    x = erase(strcat(data_trl.label(113:127,1),'-',data_trl.label(114:128,1)),"-ref");
    y = erase(strcat(data_trl.label(129:143,1),'-',data_trl.label(130:144,1)),"-ref");
    p_p = erase(strcat(data_trl.label(145:155,1),'-',data_trl.label(146:156,1)),"-ref");
    h_p = erase(strcat(data_trl.label(157:167,1),'-',data_trl.label(158:168,1)),"-ref");
    t_p  = erase(strcat(data_trl.label(169:174,1),'-',data_trl.label(170:175,1)),"-ref");
    
    m_bip.labelnew = [a;b;f;h;j;p;t;v;w;x;y;p_p;h_p;t_p];

    a_tra = [eye(15) zeros(15,1)] + [zeros(15,1) -eye(15)]; %i put how many of each letter-1
    b_tra = [eye(9) zeros(9,1)] + [zeros(9,1) -eye(9)];
    f_tra = [eye(9) zeros(9,1)] + [zeros(9,1) -eye(9)];
    h_tra = [eye(11) zeros(11,1)] + [zeros(11,1) -eye(11)];
    j_tra = [eye(15) zeros(15,1)] + [zeros(15,1) -eye(15)];
    p_tra = [eye(9) zeros(9,1)] + [zeros(9,1) -eye(9)];
    t_tra = [eye(11) zeros(11,1)] + [zeros(11,1) -eye(11)]; 
    v_tra = [eye(9) zeros(9,1)] + [zeros(9,1) -eye(9)];
    w_tra = [eye(15) zeros(15,1)] + [zeros(15,1) -eye(15)];
    x_tra = [eye(15) zeros(15,1)] + [zeros(15,1) -eye(15)];
    y_tra = [eye(15) zeros(15,1)] + [zeros(15,1) -eye(15)];
    p_p_tra = [eye(11) zeros(11,1)] + [zeros(11,1) -eye(11)];
    h_p_tra = [eye(11) zeros(11,1)] + [zeros(11,1) -eye(11)]; 
    t_p_tra = [eye(6) zeros(6,1)] + [zeros(6,1) -eye(6)];
    
    tra = blkdiag(a_tra, b_tra, f_tra, h_tra, j_tra, p_tra, t_tra, v_tra, ...,
        w_tra, x_tra, y_tra, p_p_tra, h_p_tra, t_p_tra);
    figure, imagesc(tra)
    m_bip.tra = tra;

    
    cfg = [];
    cfg.montage = m_bip;
    data_bip = ft_preprocessing(cfg, data_pp); 
    
    
    
end  

if s==2
    
    nCh = min(ekg_idx,dc_idx) - 1;
    m_bip = [];
    m_bip.labelold = data_trl.label(1:nCh); % then they are not contiguous

    o = erase(strcat(data_trl.label(1:11),'-',data_trl.label(2:12)),"-ref");
    c = erase(strcat(data_trl.label(13:23),'-',data_trl.label(14:24)),"-ref");
    l = erase(strcat(data_trl.label(25:39),'-',data_trl.label(26:40)),"-ref");
    t = erase(strcat(data_trl.label(41:55),'-',data_trl.label(42:56)),"-ref");
    f = erase(strcat(data_trl.label(57:67),'-',data_trl.label(58:68)),"-ref");
    e = erase(strcat(data_trl.label(69:83),'-',data_trl.label(70:84)),"-ref");
    v = erase(strcat(data_trl.label(85:94),'-',data_trl.label(86:95)),"-ref");
    k = erase(strcat(data_trl.label(96:110),'-',data_trl.label(97:111)),"-ref");
    p = erase(strcat(data_trl.label(112:122),'-',data_trl.label(113:123)),"-ref");
    
    m_bip.labelnew = [o;c;l;t;f;e;v;k;p];
    
    o_tra = [eye(11) zeros(11,1)] + [zeros(11,1) -eye(11)];
    c_tra = [eye(11) zeros(11,1)] + [zeros(11,1) -eye(11)];
    l_tra = [eye(15) zeros(15,1)] + [zeros(15,1) -eye(15)];
    t_tra = [eye(15) zeros(15,1)] + [zeros(15,1) -eye(15)];
    f_tra = [eye(11) zeros(11,1)] + [zeros(11,1) -eye(11)];
    e_tra = [eye(15) zeros(15,1)] + [zeros(15,1) -eye(15)];
    v_tra = [eye(10) zeros(10,1)] + [zeros(10,1) -eye(10)];
    k_tra = [eye(15) zeros(15,1)] + [zeros(15,1) -eye(15)];
    p_tra = [eye(11) zeros(11,1)] + [zeros(11,1) -eye(11)];

    tra = blkdiag(o_tra, c_tra, l_tra, t_tra, f_tra, e_tra, v_tra, k_tra, p_tra);
    figure, imagesc(tra)
    m_bip.tra = tra;

    
    cfg = [];
    cfg.montage = m_bip;
    data_bip = ft_preprocessing(cfg, data_pp);     
end

if s==1
    nCh = min(ekg_idx,dc_idx) - 1;
    m_bip = [];
    m_bip.labelold = data_trl.label(1:nCh); % then they are not contiguous

    c = erase(strcat(data_trl.label(1:11),'-',data_trl.label(2:12)),"-ref"); %second index is index of the second last per letter
    f = erase(strcat(data_trl.label(13:23),'-',data_trl.label(14:24)),"-ref");
    h = erase(strcat(data_trl.label(25:35),'-',data_trl.label(26:36)),"-ref");
    k = erase(strcat(data_trl.label(37:47),'-',data_trl.label(38:48)),"-ref");
    l = erase(strcat(data_trl.label(49:63),'-',data_trl.label(50:64)),"-ref");
    m1 = erase(strcat(data_trl.label(65:71),'-',data_trl.label(66:72)),"-ref");
    m2 = erase(strcat(data_trl.label(73:78),'-',data_trl.label(74:79)),"-ref");
    o = erase(strcat(data_trl.label(80:94),'-',data_trl.label(81:95)),"-ref");
    q = erase(strcat(data_trl.label(96:102),'-',data_trl.label(97:103)),"-ref");
    t = erase(strcat(data_trl.label(104:112),'-',data_trl.label(105:113)),"-ref");
    u = erase(strcat(data_trl.label(114:128),'-',data_trl.label(115:129)),"-ref");
    y = erase(strcat(data_trl.label(130:144),'-',data_trl.label(131:145)),"-ref");

    m_bip.labelnew = [c;f;h;k;l;m1;m2;o;q;t;u;y];

    c_tra = [eye(11) zeros(11,1)] + [zeros(11,1) -eye(11)]; %i put how many of each letter-1
    f_tra = [eye(11) zeros(11,1)] + [zeros(11,1) -eye(11)];
    h_tra = [eye(11) zeros(11,1)] + [zeros(11,1) -eye(11)];
    k_tra = [eye(11) zeros(11,1)] + [zeros(11,1) -eye(11)];
    l_tra = [eye(15) zeros(15,1)] + [zeros(15,1) -eye(15)];
    m1_tra = [eye(7) zeros(7,1)] + [zeros(7,1) -eye(7)];
    m2_tra = [eye(6) zeros(6,1)] + [zeros(6,1) -eye(6)]; 
    o_tra = [eye(15) zeros(15,1)] + [zeros(15,1) -eye(15)];
    q_tra = [eye(7) zeros(7,1)] + [zeros(7,1) -eye(7)];
    t_tra = [eye(9) zeros(9,1)] + [zeros(9,1) -eye(9)];
    u_tra = [eye(15) zeros(15,1)] + [zeros(15,1) -eye(15)];
    y_tra = [eye(15) zeros(15,1)] + [zeros(15,1) -eye(15)];

    tra = blkdiag(c_tra, f_tra,h_tra,k_tra,l_tra,m1_tra,m2_tra,o_tra,q_tra,t_tra,u_tra,y_tra);
    figure, imagesc(tra)
    m_bip.tra = tra;

    
    cfg = [];
    cfg.montage = m_bip;
    data_bip = ft_preprocessing(cfg, data_pp);
    
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% 1.6: create the rejection matrix for bipolar montage
% change the dimension of the bin_remove_med/bin_remove_var
% create the analogous of bin_remove_med/bin_remove_var for re-ref bip

%% MED
% bin_remove_bip_help = zeros(nstim,size(data_bip.label,1));
% 
% for tr=1:nstim
%     via = erase(data_trl.label(bin_remove_med(tr,:)),"-ref");
%     bla = zeros(length(via),size(data_bip.label,1));
%     for i=1:length(via)
%         bla(i,:) = contains(data_bip.label,via(i));
%     end
%     bin_remove_bip_help(tr,:) = sum(bla,1); 
% end
% 
% bin_remove_med_bip = logical(bin_remove_bip_help);
% figure, imagesc(bin_remove_med_bip)

%% VAR

bin_remove_bip_help = zeros(nstim,size(data_bip.label,1));

for tr=1:nstim
    via = erase(data_trl.label(bin_remove_var(tr,:)),"-ref");
    bla = zeros(length(via),size(data_bip.label,1));
    for i=1:length(via)
        bla(i,:) = contains(data_bip.label,via(i));
    end
    bin_remove_bip_help(tr,:) = sum(bla,1); 
end

bin_remove_var_bip = logical(bin_remove_bip_help);
figure, imagesc(bin_remove_var_bip)

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% 1.7: compute the rms of the signal

% i use data_bip after removing the bad ch/trials

data_clean = data_bip;
rms_bip = zeros(nstim, length(m_bip.labelnew));
for t=1:nstim
    for c = 1:length(m_bip.labelnew)
        if bin_remove_var_bip(t,c)  %% choose here which bin mask to use!!!
            data_clean.trial{t}(c,:)=NaN;
        end
    end
    D = data_clean.trial{t}.^2;
    rms_bip(t,:) = nanmean(D,2);
end
%%
figure, imagesc(rms_bip)
caxis([0 200])
bwr = @(n)interp1([1 2], [1 1 1; 0 0 1], linspace(1, 2, n), 'linear');
colormap(bwr(100));
% title('peaks data')
%%
nanmean(nanmean(rms_bip))
% subj4: 100.0686 after rejecting skull, scalp: 96.3939
% subj0: 565.6003 after rejecting skull, scalp: 610.2002
% subj3: 322.7594 after rejecting skull, scalp: 331.6741

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% 1.8: save all in measured_s{0,3,4}.mat

close all
cd(path2output_matlab) 

if s==1
    measured_s0 = [];
    measured_s0.montage_bip = m_bip;
    measured_s0.peaks_mon = peaks_data;
    measured_s0.reject_bip = bin_remove_var_bip;
    measured_s0.rms_bip = rms_bip;
    measured_s0.rms_global = nanmean(nanmean(rms_bip));
    
    save measured_s0 measured_s0
    
elseif s==3
    measured_s4 = [];
    measured_s4.montage_bip = m_bip;
    measured_s4.peaks_mon = peaks_data;
    measured_s4.reject_bip = bin_remove_var_bip;
    measured_s4.rms_bip = rms_bip;
    measured_s4.rms_global = nanmean(nanmean(rms_bip));
    
    save measured_s4 measured_s4
    
 elseif s==2
    measured_s3 = [];
    measured_s3.montage_bip = m_bip;
    measured_s3.peaks_mon = peaks_data;
    measured_s3.reject_bip = bin_remove_var_bip;
    measured_s3.rms_bip = rms_bip;
    measured_s3.rms_global = nanmean(nanmean(rms_bip));
    
    save measured_s3 measured_s3   
end
