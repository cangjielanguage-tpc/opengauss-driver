package enc

/**
 * 国密算法SM2
 * SM2为非对称加密，基于ECC。该算法已公开。
 * 由于该算法基于ECC，故其签名速度与秘钥生成速度都快于RSA。
 * ECC 256位（SM2采用的就是ECC 256位的一种）安全强度比
 * RSA 2048位高，但运算速度快于RSA。
 * 基于： https://github.com/gotoworld/hsd-cipher-sm
 */
