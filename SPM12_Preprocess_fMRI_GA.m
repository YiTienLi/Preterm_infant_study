function SPM12_Preprocess_fMRI_GA(varargin)
% Input Format 1: SPM12_Preprocess_TMUH(EPIFileDir,debug mode)  
%Default: debug mode = 'off'
% addpath('D:\techni\fromYTL')
addpath('L:\SPM_scripts')
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% experiment-specific parameters (initial setting)
batchdir = 'L:\SPM12_batch\';
atlas_path = 'L:\atlas\resliced_atlas\'; %%%%%%%%%%%%%%%%%%%%%%%%%
% spm_path = 'C:\Program Files\MATLAB\spm12';
spm_path = 'D:\work\spm12';
% End of configuration section
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

EPIFileDir = varargin{1};

% addpath(spm_path); % comment to run in compiled spm8
spm('defaults', 'FMRI');
spm_jobman('initcfg');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%
 
crn = 1;
CurrentDir = pwd;
cd(EPIFileDir)
% dcm = cellstr(ls('*.dcm'));
% info = dicominfo(dcm{1});
% TR = info.RepetitionTime/1000;
% FunctionalFile = cellstr(ls('*nii'));
% FunctionalFile{1} = strcat(EPIFileDir,'\',FunctionalFile{1});
FunctionalFile = cellstr(ls('20*.nii'));
if isempty(FunctionalFile{1})
    FunctionalFile = cellstr(ls('s*rest_bold.nii'));
end
if isempty(FunctionalFile{1})
    FunctionalFile = cellstr(ls('s*bold.nii'));
end
if isempty(FunctionalFile{1})
    FunctionalFile = cellstr(ls('s*.nii'));
end
if isempty(FunctionalFile{1})
    FunctionalFile = cellstr(ls('f*.nii'));
end
epi = MRIread(FunctionalFile{1});
for f=1:size(epi.vol,4)
    temp{f,1} = strcat(EPIFileDir,'\',FunctionalFile{1},',',num2str(f));
end
SliceNumbers = size(epi.vol,3);
FunctionalFile = cell(1,1);
FunctionalFile{1} = temp;

dcm = cellstr(ls('*.dcm'));
if ~isempty(dcm{1})
info = dicominfo(dcm{1});
if isfield(info,'RepetitionTime')
    TR = info.RepetitionTime/1000;
else
    TR = floor(info.AcquisitionDuration/length(FunctionalFile));
end
else
    TR = 0.392;
end
if TR >= 5
    TR = 2;
end




clear matlabbatch
%%%%%%%%%%%%%%%%%
%%%    preprocess_job
matlabbatch{1}.cfg_basicio.file_dir.dir_ops.cfg_named_dir.name = 'subject directory';
matlabbatch{1}.cfg_basicio.file_dir.dir_ops.cfg_named_dir.dirs = {{EPIFileDir}};
matlabbatch{end+1}.cfg_basicio.file_dir.dir_ops.cfg_cd.dir(1) = cfg_dep('Named Directory Selector: subject directory(1)', substruct('.','val', '{}',{1}, '.','val', '{}',{1}, '.','val', '{}',{1}, '.','val', '{}',{1}), substruct('.','dirs', '{}',{1}));

%% reslice
matlabbatch{end+1}.spm.temporal.st.scans = FunctionalFile;
matlabbatch{end}.spm.temporal.st.nslices = SliceNumbers;
matlabbatch{end}.spm.temporal.st.tr = TR;
matlabbatch{end}.spm.temporal.st.ta = TR-(TR/SliceNumbers);
if(mod(SliceNumbers,2)~=1)
    matlabbatch{end}.spm.temporal.st.so = [2:2:SliceNumbers 1:2:(SliceNumbers-1)];
else
    % matlabbatch{end}.spm.temporal.st.so = [1:SliceNumbers];
    matlabbatch{end}.spm.temporal.st.so = [2:2:(SliceNumbers-1) 1:2:SliceNumbers];
end
matlabbatch{end}.spm.temporal.st.refslice = 2;
matlabbatch{end}.spm.temporal.st.prefix = 'a';

%% realignment
matlabbatch{end+1}.spm.spatial.realign.estwrite.data{1}(1) = cfg_dep('Slice Timing: Slice Timing Corr. Images (Sess 1)', substruct('.','val', '{}',{3}, '.','val', '{}',{1}, '.','val', '{}',{1}), substruct('()',{1}, '.','files'));
matlabbatch{end}.spm.spatial.realign.estwrite.eoptions.quality = 0.9;
matlabbatch{end}.spm.spatial.realign.estwrite.eoptions.sep = 4;
matlabbatch{end}.spm.spatial.realign.estwrite.eoptions.fwhm = 5;
matlabbatch{end}.spm.spatial.realign.estwrite.eoptions.rtm = 1;
matlabbatch{end}.spm.spatial.realign.estwrite.eoptions.interp = 2;
matlabbatch{end}.spm.spatial.realign.estwrite.eoptions.wrap = [0 0 0];
matlabbatch{end}.spm.spatial.realign.estwrite.eoptions.weight = {''};
matlabbatch{end}.spm.spatial.realign.estwrite.roptions.which = [2 1];
matlabbatch{end}.spm.spatial.realign.estwrite.roptions.interp = 4;
matlabbatch{end}.spm.spatial.realign.estwrite.roptions.wrap = [0 0 0];
matlabbatch{end}.spm.spatial.realign.estwrite.roptions.mask = 1;
matlabbatch{end}.spm.spatial.realign.estwrite.roptions.prefix = 'r';

% %% Cor (est)
% matlabbatch{end+1}.spm.spatial.coreg.estimate.ref(1) = cfg_dep('Realign: Estimate & Reslice: Mean Image', substruct('.','val', '{}',{4}, '.','val', '{}',{1}, '.','val', '{}',{1}, '.','val', '{}',{1}), substruct('.','rmean'));
% matlabbatch{end}.spm.spatial.coreg.estimate.source = Seg1;
% % matlabbatch{end}.spm.spatial.coreg.estimate.other(1) = cfg_dep('Realign: Estimate & Reslice: Realigned Images (Sess 1)', substruct('.','val', '{}',{2}, '.','val', '{}',{1}, '.','val', '{}',{1}, '.','val', '{}',{1}), substruct('.','sess', '()',{1}, '.','cfiles'));
% % matlabbatch{end}.spm.spatial.coreg.estimate.other(1) = cfg_dep('Realign: Estimate & Reslice: Resliced Images (Sess 1)', substruct('.','val', '{}',{4}, '.','val', '{}',{1}, '.','val', '{}',{1}, '.','val', '{}',{1}), substruct('.','sess', '()',{1}, '.','rfiles'));
% 
% matlabbatch{end}.spm.spatial.coreg.estimate.eoptions.cost_fun = 'nmi';
% matlabbatch{end}.spm.spatial.coreg.estimate.eoptions.sep = [4 2];
% matlabbatch{end}.spm.spatial.coreg.estimate.eoptions.tol = [0.02 0.02 0.02 0.001 0.001 0.001 0.01 0.01 0.01 0.001 0.001 0.001];
% matlabbatch{end}.spm.spatial.coreg.estimate.eoptions.fwhm = [7 7];

%% Nor (est)
matlabbatch{end+1}.spm.spatial.normalise.est.subj.vol(1) = cfg_dep('Realign: Estimate & Reslice: Mean Image', substruct('.','val', '{}',{4}, '.','val', '{}',{1}, '.','val', '{}',{1}, '.','val', '{}',{1}), substruct('.','rmean'));
matlabbatch{end}.spm.spatial.normalise.est.eoptions.biasreg = 0.0001;
matlabbatch{end}.spm.spatial.normalise.est.eoptions.biasfwhm = 60;
matlabbatch{end}.spm.spatial.normalise.est.eoptions.tpm = {[atlas_path '\TPM.nii']};
matlabbatch{end}.spm.spatial.normalise.est.eoptions.affreg = 'subj';
matlabbatch{end}.spm.spatial.normalise.est.eoptions.reg = [0 0.001 0.5 0.05 0.2];
matlabbatch{end}.spm.spatial.normalise.est.eoptions.fwhm = 0;
matlabbatch{end}.spm.spatial.normalise.est.eoptions.samp = 3;

%% Seg
% %  if isempty(Seg1{1}) | isempty(Seg2{1})
%     matlabbatch{end+1}.spm.spatial.preproc.channel.vols(1) = cfg_dep('Realign: Estimate & Reslice: Mean Image', substruct('.','val', '{}',{4}, '.','val', '{}',{1}, '.','val', '{}',{1}, '.','val', '{}',{1}), substruct('.','rmean'));
%     matlabbatch{end}.spm.spatial.preproc.channel.biasreg = 0.001;
%     matlabbatch{end}.spm.spatial.preproc.channel.biasfwhm = 60;
%     matlabbatch{end}.spm.spatial.preproc.channel.write = [1 1];
%     
%     matlabbatch{end}.spm.spatial.preproc.tissue(1).tpm = {[spm_path '\tpm\TPM.nii,1']};
%     matlabbatch{end}.spm.spatial.preproc.tissue(1).ngaus = 1;
%     matlabbatch{end}.spm.spatial.preproc.tissue(1).native = [1 1];
%     matlabbatch{end}.spm.spatial.preproc.tissue(1).warped = [1 1];
%     matlabbatch{end}.spm.spatial.preproc.tissue(2).tpm = {[spm_path '\tpm\TPM.nii,2']};
%     matlabbatch{end}.spm.spatial.preproc.tissue(2).ngaus = 1;
%     matlabbatch{end}.spm.spatial.preproc.tissue(2).native = [1 1];
%     matlabbatch{end}.spm.spatial.preproc.tissue(2).warped = [1 1];
%     matlabbatch{end}.spm.spatial.preproc.tissue(3).tpm = {[spm_path '\tpm\TPM.nii,3']};
%     matlabbatch{end}.spm.spatial.preproc.tissue(3).ngaus = 2;
%     matlabbatch{end}.spm.spatial.preproc.tissue(3).native = [1 1];
%     matlabbatch{end}.spm.spatial.preproc.tissue(3).warped = [1 1];
%     matlabbatch{end}.spm.spatial.preproc.tissue(4).tpm = {[spm_path '\tpm\TPM.nii,4']};
%     matlabbatch{end}.spm.spatial.preproc.tissue(4).ngaus = 3;
%     matlabbatch{end}.spm.spatial.preproc.tissue(4).native = [1 1];
%     matlabbatch{end}.spm.spatial.preproc.tissue(4).warped = [1 1];
%     matlabbatch{end}.spm.spatial.preproc.tissue(5).tpm = {[spm_path '\tpm\TPM.nii,5']};
%     matlabbatch{end}.spm.spatial.preproc.tissue(5).ngaus = 4;
%     matlabbatch{end}.spm.spatial.preproc.tissue(5).native = [1 1];
%     matlabbatch{end}.spm.spatial.preproc.tissue(5).warped = [1 1];
%     matlabbatch{end}.spm.spatial.preproc.tissue(6).tpm = {[spm_path '\tpm\TPM.nii,6']};
%     matlabbatch{end}.spm.spatial.preproc.tissue(6).ngaus = 2;
%     matlabbatch{end}.spm.spatial.preproc.tissue(6).native = [0 0];
%     matlabbatch{end}.spm.spatial.preproc.tissue(6).warped = [0 0];
% 
%     matlabbatch{end}.spm.spatial.preproc.warp.mrf = 1;
%     matlabbatch{end}.spm.spatial.preproc.warp.cleanup = 1;
%     matlabbatch{end}.spm.spatial.preproc.warp.reg = [0 0.001 0.5 0.05 0.2];
%     matlabbatch{end}.spm.spatial.preproc.warp.affreg = 'eastern';
%     matlabbatch{end}.spm.spatial.preproc.warp.fwhm = 0;
%     matlabbatch{end}.spm.spatial.preproc.warp.samp = 3;
%     matlabbatch{end}.spm.spatial.preproc.warp.write = [1 1];

%% Normalize epis
% if isempty(Seg1{1}) | isempty(Seg2{1})
matlabbatch{end+1}.spm.spatial.normalise.write.subj.def(1) = cfg_dep('Normalise: Estimate: Deformation (Subj 1)', substruct('.','val', '{}',{5}, '.','val', '{}',{1}, '.','val', '{}',{1}, '.','val', '{}',{1}), substruct('()',{1}, '.','def'));
matlabbatch{end}.spm.spatial.normalise.write.subj.resample(1) = cfg_dep('Realign: Estimate & Reslice: Resliced Images (Sess 1)', substruct('.','val', '{}',{4}, '.','val', '{}',{1}, '.','val', '{}',{1}, '.','val', '{}',{1}), substruct('.','sess', '()',{1}, '.','rfiles'));
% matlabbatch{end+1}.spm.spatial.normalise.write.subj.def(1) = Seg2;
% end
% matlabbatch{end}.spm.spatial.normalise.write.subj.resample(1) = cfg_dep('Realign: Estimate & Reslice: Resliced Images (Sess 1)', substruct('.','val', '{}',{4}, '.','val', '{}',{1}, '.','val', '{}',{1}, '.','val', '{}',{1}), substruct('.','sess', '()',{1}, '.','rfiles'));% matlabbatch{end}.spm.spatial.normalise.write.subj.resample(2) = cfg_dep('Realign: Estimate & Reslice: Mean Image', substruct('.','val', '{}',{2}, '.','val', '{}',{1}, '.','val', '{}',{1}, '.','val', '{}',{1}), substruct('.','rmean'));
% matlabbatch{end}.spm.spatial.normalise.write.subj.resample(1) = cfg_dep('Coregister: Estimate: Coregistered Images', substruct('.','val', '{}',{5}, '.','val', '{}',{1}, '.','val', '{}',{1}, '.','val', '{}',{1}), substruct('.','cfiles'));
% matlabbatch{end}.spm.spatial.normalise.write.subj.resample(1) = cfg_dep('Coregister: Estimate & Reslice: Resliced Images', substruct('.','val', '{}',{4}, '.','val', '{}',{1}, '.','val', '{}',{1}, '.','val', '{}',{1}), substruct('.','rfiles'));
matlabbatch{end}.spm.spatial.normalise.write.woptions.bb = [-48.5313 -84.5313 -39.0078
                                                          51.9688 51.9687 68.9922];
matlabbatch{end}.spm.spatial.normalise.write.woptions.vox = [3 3 3];
matlabbatch{end}.spm.spatial.normalise.write.woptions.interp = 4;
matlabbatch{end}.spm.spatial.normalise.write.woptions.prefix = 'w';

%% Smooth epi
matlabbatch{end+1}.spm.spatial.smooth.data(1) = cfg_dep('Normalise: Write: Normalised Images (Subj 1)', substruct('.','val', '{}',{6}, '.','val', '{}',{1}, '.','val', '{}',{1}, '.','val', '{}',{1}), substruct('()',{1}, '.','files'));
% matlabbatch{end+1}.spm.spatial.smooth.data(1) = cfg_dep('Normalise: Estimate & Write: Normalised Images (Subj 1)', substruct('.','val', '{}',{5}, '.','val', '{}',{1}, '.','val', '{}',{1}, '.','val', '{}',{1}), substruct('()',{1}, '.','files'));
matlabbatch{end}.spm.spatial.smooth.fwhm = [3 3 3];
matlabbatch{end}.spm.spatial.smooth.dtype = 0;
matlabbatch{end}.spm.spatial.smooth.im = 0;
matlabbatch{end}.spm.spatial.smooth.prefix = 's';

%% fMRI 3Dto4D
matlabbatch{end+1}.spm.util.cat.vols(1) = cfg_dep('Smooth: Smoothed Images', substruct('.','val', '{}',{7}, '.','val', '{}',{1}, '.','val', '{}',{1}), substruct('.','files'));matlabbatch{end}.spm.util.cat.name = 'fMRI_4D.nii';
matlabbatch{end}.spm.util.cat.dtype = 16;

%% Normalize mean epi
% if isempty(Seg1{1}) | isempty(Seg2{1})
matlabbatch{end+1}.spm.spatial.normalise.write.subj.def(1) = cfg_dep('Normalise: Estimate: Deformation (Subj 1)', substruct('.','val', '{}',{5}, '.','val', '{}',{1}, '.','val', '{}',{1}, '.','val', '{}',{1}), substruct('()',{1}, '.','def'));
% end
matlabbatch{end}.spm.spatial.normalise.write.subj.resample(1) = cfg_dep('Realign: Estimate & Reslice: Mean Image', substruct('.','val', '{}',{4}, '.','val', '{}',{1}, '.','val', '{}',{1}, '.','val', '{}',{1}), substruct('.','rmean'));
% matlabbatch{end}.spm.spatial.normalise.write.subj.resample(1) = cfg_dep('Coregister: Estimate: Coregistered Images', substruct('.','val', '{}',{6-req}, '.','val', '{}',{1}, '.','val', '{}',{1}, '.','val', '{}',{1}), substruct('.','cfiles'));
% matlabbatch{end}.spm.spatial.normalise.write.subj.resample(1) = cfg_dep('Coregister: Estimate & Reslice: Resliced Images', substruct('.','val', '{}',{4}, '.','val', '{}',{1}, '.','val', '{}',{1}, '.','val', '{}',{1}), substruct('.','rfiles'));
matlabbatch{end}.spm.spatial.normalise.write.woptions.bb = [-48.5313 -84.5313 -39.0078
                                                          51.9688 51.9687 68.9922];
matlabbatch{end}.spm.spatial.normalise.write.woptions.vox = [3 3 3];
matlabbatch{end}.spm.spatial.normalise.write.woptions.interp = 4;
matlabbatch{end}.spm.spatial.normalise.write.woptions.prefix = 'w';

%% Bias Field est
% % matlabbatch{end+1}.spm.spatial.preproc.channel.vols = cfg_dep('Realign: Estimate & Reslice: Resliced Images (Sess 1)', substruct('.','val', '{}',{4}, '.','val', '{}',{1}, '.','val', '{}',{1}, '.','val', '{}',{1}), substruct('.','sess', '()',{1}, '.','rfiles'));
% matlabbatch{end+1}.spm.spatial.preproc.channel.vols(1) = cfg_dep('Normalise: Write: Normalised Images (Subj 1)', substruct('.','val', '{}',{10}, '.','val', '{}',{1}, '.','val', '{}',{1}, '.','val', '{}',{1}), substruct('()',{1}, '.','files'));
% matlabbatch{end}.spm.spatial.preproc.channel.biasreg = 0.001;
% matlabbatch{end}.spm.spatial.preproc.channel.biasfwhm = 60;
% matlabbatch{end}.spm.spatial.preproc.channel.write = [1 1];
% matlabbatch{end}.spm.spatial.preproc.tissue(1).tpm = {[atlas_path '\TPM.nii,1']};
% matlabbatch{end}.spm.spatial.preproc.tissue(1).ngaus = 1;
% matlabbatch{end}.spm.spatial.preproc.tissue(1).native = [1 0];
% matlabbatch{end}.spm.spatial.preproc.tissue(1).warped = [0 0];
% matlabbatch{end}.spm.spatial.preproc.tissue(2).tpm = {[atlas_path '\TPM.nii,2']};
% matlabbatch{end}.spm.spatial.preproc.tissue(2).ngaus = 1;
% matlabbatch{end}.spm.spatial.preproc.tissue(2).native = [1 0];
% matlabbatch{end}.spm.spatial.preproc.tissue(2).warped = [0 0];
% matlabbatch{end}.spm.spatial.preproc.tissue(3).tpm = {[atlas_path '\TPM.nii,3']};
% matlabbatch{end}.spm.spatial.preproc.tissue(3).ngaus = 2;
% matlabbatch{end}.spm.spatial.preproc.tissue(3).native = [1 0];
% matlabbatch{end}.spm.spatial.preproc.tissue(3).warped = [0 0];
% % matlabbatch{end}.spm.spatial.preproc.tissue(4).tpm = {[spm_path '\tpm\TPM.nii,4']};
% % matlabbatch{end}.spm.spatial.preproc.tissue(4).ngaus = 3;
% % matlabbatch{end}.spm.spatial.preproc.tissue(4).native = [1 0];
% % matlabbatch{end}.spm.spatial.preproc.tissue(4).warped = [0 0];
% % matlabbatch{end}.spm.spatial.preproc.tissue(5).tpm = {[spm_path '\tpm\TPM.nii,5']};
% % matlabbatch{end}.spm.spatial.preproc.tissue(5).ngaus = 4;
% % matlabbatch{end}.spm.spatial.preproc.tissue(5).native = [1 0];
% % matlabbatch{end}.spm.spatial.preproc.tissue(5).warped = [0 0];
% % matlabbatch{end}.spm.spatial.preproc.tissue(6).tpm = {[spm_path '\tpm\TPM.nii,6']};
% % matlabbatch{end}.spm.spatial.preproc.tissue(6).ngaus = 2;
% % matlabbatch{end}.spm.spatial.preproc.tissue(6).native = [0 0];
% % matlabbatch{end}.spm.spatial.preproc.tissue(6).warped = [0 0];
% matlabbatch{end}.spm.spatial.preproc.warp.mrf = 1;
% matlabbatch{end}.spm.spatial.preproc.warp.cleanup = 2;
% matlabbatch{end}.spm.spatial.preproc.warp.reg = [0 0.001 0.5 0.05 0.2];
% matlabbatch{end}.spm.spatial.preproc.warp.affreg = 'subj';
% matlabbatch{end}.spm.spatial.preproc.warp.fwhm = 0;
% matlabbatch{end}.spm.spatial.preproc.warp.samp = 3;
% matlabbatch{end}.spm.spatial.preproc.warp.write = [0 0];

%%
%%%%%%%%%%
c = clock;

matfile = sprintf('%spreprocess_%d.mat', batchdir, c(1)*100000000 + c(2)*1000000 + c(3)*10000 + c(4)*100 + c(5));
%%
% save(matfile,'matlabbatch');
jobs = matfile;
if nargin>=2
    spm_jobman('interactive',matlabbatch);
else
    spm_jobman('run',matlabbatch);
end
% if isempty(Seg1{1}) | isempty(Seg2{1})
% cd(atlas_path)
% movefile('z*',T1_path);
% movefile('rw*',T1_path);
% end

%% Bias field correction
% cd(EPIFileDir)
% bfdir = cellstr(ls('BiasF*.nii'));
% bf = MRIread(bfdir{1});
% fMRIdir = cellstr(ls('fMRI_4D.nii'));
% fMRI = MRIread(fMRIdir{1});
% for ii = 1:size(fMRI.vol,4)
%     fMRI_new(:,:,:,ii) = fMRI.vol(:,:,:,ii).*bf.vol;
% end
% fMRI.vol = fMRI_new;
% MRIwrite(fMRI,'BiasCorrected_fMRI_4D.nii');

 %% delete redundant files
cd(EPIFileDir)
    
delTarget = {'a*nii','ra*nii','wra*nii','swra*nii'};
         
for d = 1:length(delTarget)
    DelFile = cellstr(ls(delTarget{d}));
    if(length(DelFile)==1)
       continue
    else
       for df = 1:length(DelFile)
           delete(DelFile{df})
       end
   end
end

%    dat = cellstr(ls('rp*txt'));   
%     A=importdata(dat{1});
%     if max(max(A))>=3 || min(min(A))<=-3
%         fprintf('Subj movement exceed the limit!!! Plz Check!!!!\n')
%         fprintf('Subj movement exceed the limit!!! Plz Check!!!!\n')
%         fprintf('Subj movement exceed the limit!!! Plz Check!!!!\n')
%     end

cd(CurrentDir)


end

