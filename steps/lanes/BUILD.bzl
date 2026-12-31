"""How the vector loops are compiled, those of the words and the fused one alike."""

V4 = ["-std=c++20", "-O3", "-march=x86-64-v4", "-mavx512vbmi", "-mavx512vbmi2", "-mavx512vpopcntdq", "-mpopcnt", "-mbmi2", "-mtune=znver5"]
