%% compare simulated and measured potentials
% check if the number of dipoles/electrodes are the same as the ones used in the measured configuration
% re-reference the simulated potential into bipolar (same transformation matrix)
% find the scaling factor between simulated and measured
% eliminate the same combinations of trials/channels there were eliminated from the measured potentials

clear
clc
close all

%% define path variables 
path2fieldtrip = 'path2fieldtrip';
path2repo = 'path2repo_validationSeeg';
path2output_matlab = [path2repo,'/output_matlab'];
path2scripts_matlab = [path2repo,'/scripts_matlab'];
path2npy_matlab = [path2repo,'scripts_matlab/functions/npy-matlab-master/npy-matlab'];
path2output_python = [path2repo,'/output_python'];
path2fig = [path2repo,'/figures'];
path2functions_matlab = [path2repo,'/functions'];

%% set/add the paths
cd(path2scripts_matlab)
addpath(path2fieldtrip)
ft_defaults;
addpath(path2npy_matlab)
addpath(path2functions_matlab)

%% select the id of the subject (s0 has id=1, s3 has id=2, s4 has id=3)
for s=1:3

%% 1.1: load measured and simulated potentials

if s==1
    %dipoles
    load([path2output_matlab,'/dipole_label_s0'])
    dip_name = dipole_label_s0;
    clear dipole_label_s0
    %elec
    load([path2output_matlab,'/elec_s0'])
    elec_name = elec_s0.label;
    clear elec_s0
    %simulated data
    peaks_mon_3c = readNPY([path2output_python,'/sol_tm_s0_3c.npy']);
    peaks_mon_4c = readNPY([path2output_python,'/sol_tm_s0_4c.npy']); 
    peaks_mon_5c = readNPY([path2output_python,'/sol_tm_s0_5c.npy']); 
    %measured data
    load([path2output_matlab,'/measured_s0'])
    measured = measured_s0;
    clear measured_s0
elseif s==2 
    %dipoles
    load([path2output_matlab,'/dipole_label_s3'])
    dip_name = dipole_label_s3;
    clear dipole_label_s3
    %elec
    load([path2output_matlab,'/elec_s3'])
    elec_name = elec_s3.label;
    clear elec_s3
    %simulated data
    peaks_mon_3c = readNPY([path2output_python,'/sol_tm_s3_3c.npy']);
    peaks_mon_4c = readNPY([path2output_python,'/sol_tm_s3_4c.npy']);
    peaks_mon_5c = readNPY([path2output_python,'/sol_tm_s3_5c.npy']);
    %measured data
    load([path2output_matlab,'/measured_s3'])
    measured = measured_s3;
    clear measured_s3
    
elseif s==3 
    %dipoles
    load([path2output_matlab,'/dipole_label_s4'])
    dip_name = dipole_label_s4;
    clear dipole_label_s4
    %elec
    load([path2output_matlab,'/elec_s4'])
    elec_name = elec_s4.label;
    clear elec_s4
    %simulated data
    peaks_mon_3c = readNPY([path2output_python,'/sol_tm_s4_3c.npy']);
    peaks_mon_4c = readNPY([path2output_python,'/sol_tm_s4_4c.npy']);
    peaks_mon_5c = readNPY([path2output_python,'/sol_tm_s4_5c.npy']);
    %measured data
    load([path2output_matlab,'/measured_s4'])
    measured = measured_s4;   
    clear measured_s4
    
end


%%
simulated = [];
simulated.peaks_mon_3c = peaks_mon_3c;
simulated.peaks_mon_4c = peaks_mon_4c;
simulated.peaks_mon_5c = peaks_mon_5c;

simulated.eleclabels = elec_name;
simulated.diplabels = dip_name;

%% 1.2: ad-hoc adjustements for subject0 and subject4
% for subject0 I have to eliminate M9 from the simulated data: M9 is not in the measured data!
if s==1
    m9_idx = 73;
    simulated.peaks_mon_3c(:,m9_idx) = [];
    simulated.peaks_mon_4c(:,m9_idx) = [];
    simulated.peaks_mon_5c(:,m9_idx) = [];
    simulated.eleclabels(m9_idx) = [];
elseif s==3 %for subject 4 i keep only dipoles until 17 included
    measured.peaks_mon(18:end,:) = []; 
    measured.peaks_mon(:,176:end) = [];
    measured.reject_bip(18:end,:) = []; 
    
elseif s==2 %for subject3 I have to re-arrange the order of the elec in simulated (and adjust the number)

    meas_noref = erase(measured.montage_bip.labelold,"-ref");
    sim_noref = simulated.eleclabels;

    bb = ismember(simulated.eleclabels,meas_noref);

    cc = sim_noref;
    cc = cc(bb);

    aa = ismember(meas_noref,cc);

    dd = meas_noref;
    dd = dd(aa);

    [tf, idx] = ismember(dd,cc);

    new_sim = cc(idx); %idx is the sorting array to apply also to the simulated data:

    simulated.peaks_mon_3c = simulated.peaks_mon_3c(:,bb);
    simulated.peaks_mon_4c = simulated.peaks_mon_4c(:,bb);
    simulated.peaks_mon_5c = simulated.peaks_mon_5c(:,bb);

    simulated.peaks_mon_3c = simulated.peaks_mon_3c(:,idx);
    simulated.peaks_mon_4c = simulated.peaks_mon_4c(:,idx);
    simulated.peaks_mon_5c = simulated.peaks_mon_5c(:,idx);
    simulated.eleclabels_old = simulated.eleclabels;
    simulated.eleclabels_new_bip = dd;

    simulated = rmfield(simulated,'eleclabels');
    
    measured.montage_bip.tra_orig = measured.montage_bip.tra;
    % i modify also the montage transformation matrix
    measured.montage_bip.tra = measured.montage_bip.tra(:,bb);

end


%% re-reference to bipolar the simulated data

simulated.peaks_bip_3c = simulated.peaks_mon_3c*measured.montage_bip.tra';
simulated.peaks_bip_4c = simulated.peaks_mon_4c*measured.montage_bip.tra';
simulated.peaks_bip_5c = simulated.peaks_mon_5c*measured.montage_bip.tra';


%% re-reference to bipolar the measured peaks
if s==2
    measured.peaks_bip = measured.peaks_mon*measured.montage_bip.tra_orig';
else
    measured.peaks_bip = measured.peaks_mon*measured.montage_bip.tra';
end


%% reject combinations of trials and channels in both the measured and simulated potentials

measured.cleanpeaks_bip = measured.peaks_bip;
measured.cleanpeaks_bip(measured.reject_bip) = NaN;

simulated.cleanpeaks_bip_3c = simulated.peaks_bip_3c;
simulated.cleanpeaks_bip_3c(measured.reject_bip) = NaN;

simulated.cleanpeaks_bip_4c = simulated.peaks_bip_4c;
simulated.cleanpeaks_bip_4c(measured.reject_bip) = NaN;

simulated.cleanpeaks_bip_5c = simulated.peaks_bip_5c;
simulated.cleanpeaks_bip_5c(measured.reject_bip) = NaN;


%% visualize a bit

figure, subplot 411 
imagesc(measured.cleanpeaks_bip)
subplot 412, imagesc(simulated.cleanpeaks_bip_3c)
subplot 413, imagesc(simulated.cleanpeaks_bip_4c)
subplot 414, imagesc(simulated.cleanpeaks_bip_5c)


%% 1.3: compute absolute difference 

sf = 200; % scaling factor
abs_err_3c = abs(measured.cleanpeaks_bip - sf*(simulated.cleanpeaks_bip_3c));
abs_err_4c = abs(measured.cleanpeaks_bip - sf*(simulated.cleanpeaks_bip_4c));
abs_err_5c = abs(measured.cleanpeaks_bip - sf*(simulated.cleanpeaks_bip_5c));

a = abs_err_3c(:);
a = a(~isnan(a));
ll = length(a);

b = abs_err_4c(:);
b = b(~isnan(b));

c = abs_err_5c(:);
c = c(~isnan(c));

figure, stairs(sort(a),100*(1:ll)/ll,'linewidth',6)
hold on, stairs(sort(b),100*(1:ll)/ll,'linewidth',4)
hold on, stairs(sort(c),100*(1:ll)/ll,'linewidth',2)
xlim([0 100])
ylim([0 100])
y = 80;
line([0 10000],[y,y],'Color','black','LineStyle','--')
ylabel('CRF%','FontSize',20 )
xlabel('absolute error (\muV)','FontSize',20)
grid on
legend('3C','4C', '5C','80%','Location','southeast')
set(gca,'FontSize',20)
hold on
title(['subj with s=', num2str(s)])
saveas(gcf,[path2fig,'/crf_subj',num2str(s)],'epsc')
%% changing the scaling factor

figure
for sf=1:100:10000

abs_err_3c_sf = abs(measured.cleanpeaks_bip - sf*(simulated.cleanpeaks_bip_3c));
abs_err_4c_sf = abs(measured.cleanpeaks_bip - sf*(simulated.cleanpeaks_bip_4c));
abs_err_5c_sf = abs(measured.cleanpeaks_bip - sf*(simulated.cleanpeaks_bip_5c));

a1 = abs_err_3c_sf(:);
a1 = a1(~isnan(a1));
ll = length(a1);
b1 = abs_err_4c_sf(:);
b1 = b1(~isnan(b1));

c1 = abs_err_5c_sf(:);
c1 = c1(~isnan(c1));



stairs(sort(a1),100*(1:ll)/ll,'r','linewidth',2)
hold on, stairs(sort(b1),100*(1:ll)/ll,'b','linewidth',2)
hold on, stairs(sort(c1),100*(1:ll)/ll,'g','linewidth',2)
hold on
end
xlim([0 1000])
ylim([0 100])
y = 80;
line([0 10000],[y,y],'Color','black','LineStyle','--')
ylabel('CRF%','FontSize',20 )
xlabel('absolute error (\muV)','FontSize',20)
grid on
legend('3C','4C', '5C','Location','southeast')
set(gca,'FontSize',20)
hold on
title(['subj with s=', num2str(s)])
saveas(gcf,[path2fig,'/crf_sf_subj',num2str(s)],'epsc')

%% save the absolute error

cd(path2output_matlab)

if s==3
    abs_err_s4_3c = abs_err_3c;
    abs_err_s4_4c = abs_err_4c;
    abs_err_s4_5c = abs_err_5c;
    
    save abs_err_s4_3c abs_err_s4_3c
    save abs_err_s4_4c abs_err_s4_4c
    save abs_err_s4_5c abs_err_s4_5c
elseif s==2
    abs_err_s3_3c = abs_err_3c;
    abs_err_s3_4c = abs_err_4c;
    abs_err_s3_5c = abs_err_5c;
    
    save abs_err_s3_3c abs_err_s3_3c
    save abs_err_s3_4c abs_err_s3_4c
    save abs_err_s3_5c abs_err_s3_5c
elseif s==1
    abs_err_s0_3c = abs_err_3c;
    abs_err_s0_4c = abs_err_4c;
    abs_err_s0_5c = abs_err_5c;  
    
    save abs_err_s0_3c abs_err_s0_3c
    save abs_err_s0_4c abs_err_s0_4c
    save abs_err_s0_5c abs_err_s0_5c
end

end
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% inter subjects
clear 
clc
close all
path2output_matlab = [path2repo,'/output_matlab'];
path2fig = [path2repo,'/figures'];

cd(path2output_matlab)


load abs_err_s0_3c
load abs_err_s0_4c 
load abs_err_s0_5c

load abs_err_s3_3c
load abs_err_s3_4c 
load abs_err_s3_5c

load abs_err_s4_3c
load abs_err_s4_4c 
load abs_err_s4_5c

%%
%s0
a_s0 = abs_err_s0_3c(:);
a_s0 = a_s0(~isnan(a_s0));
ll_s0 = length(a_s0);

b_s0 = abs_err_s0_4c(:);
b_s0 = b_s0(~isnan(b_s0));

c_s0 = abs_err_s0_5c(:);
c_s0 = c_s0(~isnan(c_s0));


%s3
a_s3 = abs_err_s3_3c(:);
a_s3 = a_s3(~isnan(a_s3));
ll_s3 = length(a_s3);

b_s3 = abs_err_s3_4c(:);
b_s3 = b_s3(~isnan(b_s3));

c_s3 = abs_err_s3_5c(:);
c_s3 = c_s3(~isnan(c_s3));

%s4
a_s4 = abs_err_s4_3c(:);
a_s4 = a_s4(~isnan(a_s4));
ll_s4 = length(a_s4);

b_s4 = abs_err_s4_4c(:);
b_s4 = b_s4(~isnan(b_s4));

c_s4 = abs_err_s4_5c(:);
c_s4 = c_s4(~isnan(c_s4));

%% 1.4: compute and visualize the cumulative relative frequency curve of absolute error for all subjects, for all models

figure
         stairs(sort(a_s0),100*(1:ll_s0)/ll_s0,'linewidth',6)
hold on, stairs(sort(b_s0),100*(1:ll_s0)/ll_s0,'linewidth',4)
hold on, stairs(sort(c_s0),100*(1:ll_s0)/ll_s0,'linewidth',2)

hold on, stairs(sort(a_s3),100*(1:ll_s3)/ll_s3,'linewidth',6)
hold on, stairs(sort(b_s3),100*(1:ll_s3)/ll_s3,'linewidth',4)
hold on, stairs(sort(c_s3),100*(1:ll_s3)/ll_s3,'linewidth',2)

hold on, stairs(sort(a_s4),100*(1:ll_s4)/ll_s4,'linewidth',6)
hold on, stairs(sort(b_s4),100*(1:ll_s4)/ll_s4,'linewidth',4)
hold on, stairs(sort(c_s4),100*(1:ll_s4)/ll_s4,'linewidth',2)

xlim([0 100])
ylim([0 100])
y = 80;
line([0 10000],[y,y],'Color','black','LineStyle','--')
ylabel('CRF%','FontSize',20 )
xlabel('absolute error (\muV)','FontSize',20)
grid on
legend('s0-3C','s0-4C', 's0-5C','s3-3C','s3-4C', 's3-5c','s4-3C','s4-4C', 's4-5C','Location','southeast')
set(gca,'FontSize',20)
saveas(gcf,[path2fig,'/crf_abs_err_all_100'],'epsc')

%% relative error (also saved in measured_s0.rms_global)

rms_s0 = 610.2002;
rms_s3 = 331.6741;
rms_s4 = 96.3939;

%% 1.5: compute and visualize the cumulative relative frequency curve of relative error for all subjects, for all models

figure
         stairs(sort(100*a_s0./rms_s0),100*(1:ll_s0)/ll_s0,'linewidth',6)
hold on, stairs(sort(100*b_s0./rms_s0),100*(1:ll_s0)/ll_s0,'linewidth',4)
hold on, stairs(sort(100*c_s0./rms_s0),100*(1:ll_s0)/ll_s0,'linewidth',2)

hold on, stairs(sort(100*a_s3./rms_s3),100*(1:ll_s3)/ll_s3,'linewidth',6)
hold on, stairs(sort(100*b_s3./rms_s3),100*(1:ll_s3)/ll_s3,'linewidth',4)
hold on, stairs(sort(100*c_s3./rms_s3),100*(1:ll_s3)/ll_s3,'linewidth',2)

hold on, stairs(sort(100*a_s4./rms_s4),100*(1:ll_s4)/ll_s4,'linewidth',6)
hold on, stairs(sort(100*b_s4./rms_s4),100*(1:ll_s4)/ll_s4,'linewidth',4)
hold on, stairs(sort(100*c_s4./rms_s4),100*(1:ll_s4)/ll_s4,'linewidth',2)


xlim([0 15])
ylim([0 100])
y = 80;
line([0 10000],[y,y],'Color','black','LineStyle','--')
ylabel('CRF%','FontSize',20 )
xlabel('relative error (%)','FontSize',20)
grid on
legend('s0-3C','s0-4C', 's0-5C','s3-3C','s3-4C', 's3-5c','s4-3C','s4-4C', 's4-5C','Location','southeast')
set(gca,'FontSize',20)
saveas(gcf,[path2fig,'/crf_rel_err_all'],'epsc')

%% save the relative errors

rel_err_s0_3c = 100*abs_err_s0_3c(:)./rms_s0;
rel_err_s0_4c = 100*abs_err_s0_4c(:)./rms_s0;
rel_err_s0_5c = 100*abs_err_s0_5c(:)./rms_s0;
nan_s0 = isnan(rel_err_s0_3c);

rel_err_s0_3c = rel_err_s0_3c(~nan_s0);
rel_err_s0_4c = rel_err_s0_4c(~nan_s0);
rel_err_s0_5c = rel_err_s0_5c(~nan_s0);

save rel_err_s0_3c rel_err_s0_3c
save rel_err_s0_4c rel_err_s0_4c
save rel_err_s0_5c rel_err_s0_5c
save nan_s0 nan_s0

rel_err_s3_3c = 100*abs_err_s3_3c(:)./rms_s3;
rel_err_s3_4c = 100*abs_err_s3_4c(:)./rms_s3;
rel_err_s3_5c = 100*abs_err_s3_5c(:)./rms_s3;
nan_s3 = isnan(rel_err_s3_3c);

rel_err_s3_3c = rel_err_s3_3c(~nan_s3);
rel_err_s3_4c = rel_err_s3_4c(~nan_s3);
rel_err_s3_5c = rel_err_s3_5c(~nan_s3);

save rel_err_s3_3c rel_err_s3_3c
save rel_err_s3_4c rel_err_s3_4c
save rel_err_s3_5c rel_err_s3_5c
save nan_s3 nan_s3

rel_err_s4_3c = 100*abs_err_s4_3c(:)./rms_s4;
rel_err_s4_4c = 100*abs_err_s4_4c(:)./rms_s4;
rel_err_s4_5c = 100*abs_err_s4_5c(:)./rms_s4;
nan_s4 = isnan(rel_err_s4_3c);

rel_err_s4_3c = rel_err_s4_3c(~nan_s4);
rel_err_s4_4c = rel_err_s4_4c(~nan_s4);
rel_err_s4_5c = rel_err_s4_5c(~nan_s4);

save rel_err_s4_3c rel_err_s4_3c
save rel_err_s4_4c rel_err_s4_4c
save rel_err_s4_5c rel_err_s4_5c
save nan_s4 nan_s4



%% relative error

figure
         stairs(sort(a_s0./rms_s0),100*(1:ll_s0)/ll_s0,'linewidth',6)
hold on, stairs(sort(b_s0./rms_s0),100*(1:ll_s0)/ll_s0,'linewidth',4)
hold on, stairs(sort(c_s0./rms_s0),100*(1:ll_s0)/ll_s0,'linewidth',2)

hold on, stairs(sort(a_s3./rms_s3),100*(1:ll_s3)/ll_s3,'linewidth',6)
hold on, stairs(sort(b_s3./rms_s3),100*(1:ll_s3)/ll_s3,'linewidth',4)
hold on, stairs(sort(c_s3./rms_s3),100*(1:ll_s3)/ll_s3,'linewidth',2)

hold on, stairs(sort(a_s4./rms_s4),100*(1:ll_s4)/ll_s4,'linewidth',6)
hold on, stairs(sort(b_s4./rms_s4),100*(1:ll_s4)/ll_s4,'linewidth',4)
hold on, stairs(sort(c_s4./rms_s4),100*(1:ll_s4)/ll_s4,'linewidth',2)
xlim([0 10])
ylim([0 100])
y = 80;
line([0 10000],[y,y],'Color','black','LineStyle','--')
ylabel('CRF%','FontSize',20 )
xlabel('relative error','FontSize',20)
grid on
legend('s0-3C','s0-4C', 's0-5C','s3-3C','s3-4C', 's3-5c','s4-3C','s4-4C', 's4-5C','Location','southeast')
set(gca,'FontSize',20)


%% 1.6: prepare results for creating figures

distance_tissuetype(path2output_matlab)
rms_binned(path2output_matlab)
