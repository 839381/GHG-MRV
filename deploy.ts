import {network} from "hardhat";

const { ethers } = await network.create();

const mrv = await ethers.deployContract("MRV");

await mrv.waitForDeployment();

    console.log(
        "MRV deployed to:",
        await mrv.getAddress()
    );
