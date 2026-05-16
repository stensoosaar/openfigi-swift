import Foundation
import OpenFIGI

import PlaygroundSupport
let page = PlaygroundPage.current
page.needsIndefiniteExecution = true



let requests: [Request] = [
	Request(id: Identity("US0378331005", type: .ISIN,)),
	Request(id: Identity("US0231351067", type: .ISIN,)),
	Request(id: Identity("US5949181045", type: .ISIN,)),
	//Request(id: Identity("US67066G1040", type: .ISIN,)),
	//Request(id: Identity("US5951121038", type: .ISIN,)),
	//Request(id: Identity("US64110L1061", type: .ISIN,)),
	//Request(id: Identity("US0258161092", type: .ISIN,)),
]

let figiProvider = OpenFIGI.Service
	.mapping(tasks: requests)
	.perform()


Task{
	do {
		
		for try await response in figiProvider{
			//print(response)
			print(String(repeating: "-", count: 60))
			print("\n")
		}

	} catch OpenFIGIError.httpError(let code, let body) {
		print("HTTP \(code):", String(data: body, encoding: .utf8) ?? "")
	} catch OpenFIGIError.decodingFailed(let err) {
		print("Decode failed:", err)
	} catch{
		print("unexpected error", error)
	}
}
