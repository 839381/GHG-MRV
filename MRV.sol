//SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract MRV {

	address public admin;
	address public verifier;
	address public facilityOperator;

	constructor() {
		admin = msg.sender;
	}

	modifier onlyAdmin() {
		require( 
			msg.sender == admin,
			"Only administrator allowed"
		);
		_;
	}

	modifier onlyVerifier(){
		require(
			msg.sender == verifier,
			"Only verifier allowed"
		);
		_;
	}

	modifier onlyFacilityOperator(){
		require(
			msg.sender == facilityOperator,
			"Only facility operator allowed"
		);
		_;
}


struct Facility{

	uint256 facilityID;

	string facilityName;

	bool registered;
}

struct EmissionRecord {

	uint256 facilityID;

	string reportHash;

	uint256 submissionTime;

	address submittedBy;

	bool verified;

	address verifiedBy;

	uint256 verificationTime;
}

mapping(uint256 => Facility) public facilities;

mapping(uint256 => EmissionRecord[]) public records;

event FacilityRegistered(
	uint256 facilityID,
	string facilityName
);

event ReportSubmitted(
	uint256 facilityID,
	string reportHash,
	address submittedBy
);

event ReportVerified(
	uint256 facilityID,
	uint256 reportIndex,
	address verifiedBy,
	uint256 verificationTime
);

function setVerifier(
	address _verifier
)
public onlyAdmin
{
	verifier = _verifier;
}

function setFacilityOperator(
	address _facilityOperator
)
public onlyAdmin
{
	facilityOperator = _facilityOperator;
}

function registerFacility(
	uint256 _facilityID,
	string memory _facilityName
)
public onlyAdmin
{
	require(
		!facilities[_facilityID].registered,
		"Facility already exists"
	);

	require(
		bytes(_facilityName).length > 0,
		"Facility name required"
	);

	facilities[_facilityID] =
		Facility({
			facilityID:
				_facilityID,
			facilityName:
				_facilityName,
			registered:
				true
		});

	emit FacilityRegistered(
		_facilityID,
		_facilityName
	);
}

function submitReport(
	uint256 _facilityID,
	string memory _reportHash
)
public onlyFacilityOperator
{
	require(
		facilities[_facilityID].registered,
		"Facility does not exist"
	);

	require(
		bytes(_reportHash).length > 0,
		"Hash cannot be empty"
	);

	records[_facilityID].push(
		EmissionRecord({
			facilityID:
			 	_facilityID,
			
			reportHash:
				_reportHash,
			
			submissionTime:
				block.timestamp,

			submittedBy:
				msg.sender,
			
			verified:
				false,
			
			verifiedBy:
				address(0),

			verificationTime:
				0
		})
	);

	emit ReportSubmitted(
		_facilityID,
		_reportHash,
		msg.sender
	);
}

function verifyReport(
	uint256 _facilityID,
	uint256 _recordIndex
)
public onlyVerifier
{
	require(
		_recordIndex < 
		records[_facilityID].length,
		"Invalid report index"
	);

	EmissionRecord storage record =
		records[_facilityID]
		[_recordIndex];

	require(
		!record.verified,
		"Report already verified"
	);

	record.verified = true;

	record.verifiedBy =
	msg.sender;

	record.verificationTime =
	block.timestamp;

	emit ReportVerified(
		_facilityID,
		_recordIndex,
		msg.sender,
		block.timestamp
	);
}

function getRecord(
	uint256 _facilityID,
	uint256 _recordIndex
)
public view returns(
	uint256 facilityID,
	string memory reportHash,
	uint256 submissionTime,
	address submittedBy,
	bool verified,
	address verifiedBy,
	uint256 verificationTime
)
{
	require(facilities[_facilityID].registered,
	"Facility does not exist"
	);

	require(
		_recordIndex <
		records[_facilityID].length,
		"Invalid report index"
	);

	EmissionRecord memory 
		record =
			records[_facilityID]
			[_recordIndex];

	return(
		record.facilityID,
		record.reportHash,
		record.submissionTime,
		record.submittedBy,
		record.verified,
		record.verifiedBy,
		record.verificationTime
	);
}

}



