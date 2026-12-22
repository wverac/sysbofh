# llama.cpp with the CUDA backend.
{pkgs, ...}: {
  environment.systemPackages = [(pkgs.llama-cpp.override {cudaSupport = true;})];
}
