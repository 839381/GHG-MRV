import { network } from "hardhat";

const { ethers } = await network.create();

async function main() {

const mrv: any =
    await ethers.deployContract("MRV");

await mrv.waitForDeployment();

const signer = (await ethers.getSigners())[0];

const address = await signer.getAddress();

await (

    await mrv.setVerifier(address)).wait();

await (

    await mrv.setFacilityOperator(address)).wait();

console.log("Roles assigned");

await (

    await mrv.registerFacility(1,"Plant A")).wait();

console.log("Facility registered");

await (

    await mrv.submitReport(1,"QmHash123456")).wait();

console.log("Report submitted");

await (

    await mrv.verifyReport(1,0)).wait();

console.log("Report verified");
}

main().catch((error) => {

console.error(error);

process.exitCode = 1;

});